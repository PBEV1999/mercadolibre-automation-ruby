require 'appium_lib'
require 'fileutils'
require 'time'

STDOUT.sync = true
STDOUT.set_encoding('UTF-8')

# ===============================
# 🔧 CONFIGURACIÓN DE APPIUM
# ===============================
desired_caps = {
  caps: {
    platformName: 'Android',
    deviceName: 'emulator-5554',
    appPackage: 'com.mercadolibre',
    appActivity: 'com.mercadolibre.splash.SplashActivity',
    automationName: 'UiAutomator2',
    newCommandTimeout: 180
  },
  appium_lib: {
    server_url: 'http://localhost:4723'
  }
}

# ===============================
# 🧰 FUNCIONES AUXILIARES
# ===============================
def wait_for(driver, seconds = 15)
  Selenium::WebDriver::Wait.new(timeout: seconds)
end

def snap(driver, folder, name, steps, msg, status: 'ok')
  FileUtils.mkdir_p(folder)
  path = File.join(folder, "#{name}.png")
  driver.screenshot(path) rescue nil
  steps << { msg: msg, img: File.basename(path), status: status }
end

def html_report(folder, steps, products)
  html = <<~HTML
  <!DOCTYPE html>
  <html lang="es">
  <head>
    <meta charset="utf-8">
    <title>Reporte Mercado Libre</title>
    <style>
      body { font-family: Arial, sans-serif; margin: 20px; background: #f8fafc; color: #0f172a; }
      .step { border:1px solid #cbd5e1; background:#fff; border-radius:12px; padding:14px; margin:14px 0; }
      .ok { border-left:6px solid #22c55e; }
      .fail { border-left:6px solid #ef4444; }
      img { width:100%; max-width:550px; border-radius:8px; margin-top:8px; }
      .footer { margin-top:25px; font-size:12px; color:#64748b; }
    </style>
  </head>
  <body>
    <h1>Reporte Mercado Libre</h1>
    <p>Generado: #{Time.now}</p>
  HTML

  steps.each_with_index do |s, i|
    css = s[:status] == 'ok' ? 'ok' : 'fail'
    html << "<div class='step #{css}'><b>#{i+1}. #{s[:msg]}</b><br>"
    html << "<img src='#{s[:img]}'>" if s[:img]
    html << "</div>"
  end

  unless products.empty?
    html << "<h2>📦 Primeros 5 productos</h2>"
    products.each_with_index do |p, i|
      html << "<div>#{i+1}. <b>#{p[:nombre]}</b> — #{p[:precio]}</div>"
    end
  end

  html << "<div class='footer'>Reporte generado automáticamente con Ruby + Appium</div></body></html>"
  File.write(File.join(folder, "reporte.html"), html)
end

# ===============================
# FUNCIÓN PARA LIMPIAR PRECIOS
# ===============================
def clean_price(text)
  text.gsub(/\[space\]/, '')     # elimina etiquetas [space]
      .gsub(/\[decimals\]/, '')  # elimina etiquetas [decimals]
      .gsub(/\s+/, ' ')          # normaliza espacios
      .strip
end

# ===============================
#  SCRIPT PRINCIPAL
# ===============================
timestamp = Time.now.strftime('%Y%m%d_%H%M%S')
report_dir = "reporte_ml_#{timestamp}"
steps = []
products = []

begin
  puts "✅ Abriendo aplicación Mercado Libre..."
  driver = Appium::Driver.new(desired_caps, true)
  driver.start_driver
  sleep 3
  snap(driver, report_dir, "01_home", steps, "Aplicación abierta")

  # Paso 1: Entrar como visitante
  begin
    wait_for(driver, 10).until { driver.find_element(:xpath, "//*[@text='Continuar como visitante']") }.click
    sleep 3
    snap(driver, report_dir, "02_visitante", steps, "Entrando como visitante")
  rescue
    steps << { msg: "No apareció la opción 'Continuar como visitante'", img: nil, status: 'fail' }
  end

  sleep 3

  # Paso 2: Buscar “playstation 5”
  search_toolbar = wait_for(driver, 15).until {
    driver.find_element(:id, "com.mercadolibre:id/ui_components_toolbar_search_field")
  }
  search_toolbar.click
  search_input = driver.find_element(:class_name, "android.widget.EditText")
  search_input.send_keys("playstation 5")
  driver.press_keycode(66)
  sleep 4
  snap(driver, report_dir, "03_busqueda", steps, "Búsqueda enviada: playstation 5")

  # Paso 3: Abrir menú de filtros
  begin
    filtros_btn = wait_for(driver, 10).until {
      driver.find_element(:xpath, "//*[contains(@text,'Filtros')]")
    }
    filtros_btn.click
    sleep 4
    snap(driver, report_dir, "04_filtros_abiertos", steps, "Menú de filtros abierto")
  rescue
    snap(driver, report_dir, "04_filtros_error", steps, "No se pudo abrir menú de filtros", status: 'fail')
  end

  # ==========================
  # FILTRO: CONDICIÓN = NUEVO
  # ==========================
  begin
     puts "🟡 Aplicando filtro Condición = Nuevo..."
    condicion = wait_for(driver, 5).until {
      driver.find_element(:xpath, "//*[contains(@text,'Condición')]")
    }
    condicion.click
   
    wait_for(driver, 5).until {
      driver.find_element(:xpath, "//*[contains(@text,'Nuevo')]")
    }.click
    
    sleep 4	
    snap(driver, report_dir, "05_condicion_nuevo", steps, "Filtro aplicado: Condición = Nuevo")
    driver.back 
    puts "✅ Filtro aplicado: Condición = Nuevo"   
rescue => e
    puts "⚠️ No se pudo aplicar 'Condición = Nuevo': #{e.message}"
    snap(driver, report_dir, "05_condicion_error", steps, "No se pudo aplicar Condición = Nuevo", status: 'fail')
  end

  # ==========================
  # REABRIR FILTROS
  # ==========================
  begin
    filtros_btn = wait_for(driver, 10).until {
      driver.find_element(:xpath, "//*[contains(@text,'Filtros')]")
    }
    filtros_btn.click
    sleep 4
    snap(driver, report_dir, "06_reabrir_filtros", steps, "Panel de filtros reabierto")
  rescue
    puts "⚠️ No se pudo reabrir filtros automáticamente."
  end

  # ==========================
  # ORDENAR POR MAYOR PRECIO
  # ==========================
  begin
    puts "🟡 Desplazando hasta 'Ordenar por'..."
    8.times do
      driver.execute_script(
        'mobile: scrollGesture',
        {
          left: 100,
          top: 900,
          width: 800,
          height: 1000,
          direction: 'down',
          percent: 0.9
        }
      )
      sleep 1
    end

    ordenar_por = nil
    begin
      ordenar_por = driver.find_element(:xpath, "//*[contains(@text,'Ordenar por')]")
    rescue
      ordenar_por = driver.find_element(:xpath, "//*[@content-desc='Ordenar por']") rescue nil
    end

    if ordenar_por
      ordenar_por.click
      sleep 2
      puts "✅ Se abrió el menú 'Ordenar por'"
    else
      puts "⚠️ No se encontró 'Ordenar por' visible."
    end

    begin
      mayor_precio = driver.find_element(:xpath, "//*[contains(@text,'Mayor precio')]")
      mayor_precio.click
      puts "✅ Opción 'Mayor precio' seleccionada correctamente."
    rescue
      puts "⚠️ 'Mayor precio' no detectado, haciendo tap adaptativo..."
      size = driver.manage.window.size
      x = (size.width * 0.35).to_i
      y = (size.height * 0.88).to_i
      Appium::TouchAction.new.tap(x: x, y: y).perform
      puts "✅ Tap por coordenadas relativas ejecutado (#{x}, #{y})"
    end

    sleep 4
    snap(driver, report_dir, "07_orden_mayor_precio", steps, "Orden aplicado: Mayor precio")
    driver.back
    puts "✅ Orden de mayor precio aplicado exitosamente."

  rescue => e
    puts "❌ Error al aplicar orden de mayor precio: #{e.message}"
    snap(driver, report_dir, "07_orden_error", steps, "No se pudo aplicar orden de mayor precio: #{e.message}", status: 'fail')
  end

  # Esperar que carguen resultados
  sleep 5

  # ==========================
  # EXPORTAR JERARQUÍA XML
  # ==========================
  begin
    puts "🟡 Exportando jerarquía XML visible..."
    xml_source = driver.driver.page_source
    File.write(File.join(report_dir, "debug_ui.xml"), xml_source)
    puts "✅ Archivo generado: #{File.join(report_dir, 'debug_ui.xml')}"
  rescue => e
    puts "❌ Error al exportar XML: #{e.message}"
  end

# ==========================
#  EXTRAER PRODUCTOS VISIBLES (solo 5 reales)
# ==========================
puts "🟡Buscando productos visibles..."
products = []

# Tomar hasta 3 capturas mientras se hace scroll para cubrir varios productos
3.times do |i|
  sleep 3
  snap(driver, report_dir, "resultados_#{i+1}", steps, "Vista de productos (scroll #{i+1})")

  # Capturar solo productos reales (no tienda ni anuncios)
  cards = driver.find_elements(:xpath, "//android.view.View[
    not(.//android.widget.TextView[contains(@text,'Ver tienda')]) and
    not(.//android.widget.TextView[contains(@text,'Ad')]) and
    not(.//android.widget.TextView[contains(@text,'seguidores')]) and
    .//android.widget.TextView[contains(@text,'$')]
  ]")

  cards.each do |card|
    begin
      # Título del producto (descarta textos cortos y '$')
      title_el = card.find_element(:xpath, ".//android.widget.TextView[
          string-length(@text) > 15 and
          not(contains(@text,'$')) and
          not(contains(@text,'seguidores')) and
          not(contains(@text,'Tienda'))
      ]")
      name = title_el.text.strip

      # Precio: limpio y evita meses, descuentos o %OFF
      price_els = card.find_elements(:xpath, ".//android.widget.TextView[
          contains(@text,'$') and 
          not(contains(@text,'meses')) and 
          not(contains(@text,'%')) and 
          not(contains(@text,'OFF'))
      ]")
      prices = price_els.map { |p| clean_price(p.text) }

      # Si hay dos precios (anterior y actual)
      price = if prices.size > 1 && prices[0] != prices[1]
        "#{prices[0]} → #{prices[1]}"
      else
        prices.first || "Sin precio"
      end

      # Evitar duplicados por nombre
      unless products.any? { |p| p[:nombre].casecmp?(name) }
        products << { nombre: name, precio: price }
        puts "#{products.size}. #{name} — #{price}"
      end

      # Detener cuando ya hay 5
      break if products.size >= 5
    rescue Selenium::WebDriver::Error::NoSuchElementError
      next
    end
  end

  break if products.size >= 5 # salir si ya hay 5

  # Scroll hacia abajo solo si faltan
  driver.execute_script(
    'mobile: scrollGesture',
    {
      left: 100,
      top: 800,
      width: 800,
      height: 1000,
      direction: 'down',
      percent: 0.8
    }
  )
end

ensure
  driver.driver_quit rescue nil
  html_report(report_dir, steps, products)
  puts "\n✅ Reporte generado: #{File.join(report_dir, 'reporte.html')}"
end







