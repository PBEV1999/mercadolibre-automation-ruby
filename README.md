# 🤖 Automatización Móvil de la Aplicación Mercado Libre
**Ruby + Appium + Android Studio**

Este proyecto automatiza el flujo de búsqueda y filtrado de productos en la aplicación **Mercado Libre** para Android, utilizando **Ruby** y **Appium**.  
El script realiza la búsqueda de *“PlayStation 5”*, aplica filtros, ordena los resultados y genera un **reporte HTML** con capturas de pantalla de la ejecución.

---

## 🧱 Requisitos previos

Antes de ejecutar el proyecto, asegúrate de contar con los siguientes componentes instalados:

### 💻 Sistema operativo compatible
- Windows 10 / 11  
- macOS (opcional)  

---

## 🧰 Instalación de herramientas principales

### 1️⃣ Instalar **Ruby**
Descarga e instala Ruby desde:  
🔗 [https://rubyinstaller.org/](https://rubyinstaller.org/)

Durante la instalación:
- Marca la opción **“Add Ruby executables to your PATH”**.  
- Reinicia la terminal y verifica la instalación:
  ```bash
  ruby -v
  ```
  Ejemplo:
  ```
  ruby 3.2.2p20
  ```

---

### 2️⃣ Instalar **Node.js** y **Appium**
Descarga **Node.js** desde:  
🔗 [https://nodejs.org/](https://nodejs.org/)

Luego instala Appium globalmente con npm:
```bash
npm install -g appium
```

Verifica las versiones instaladas:
```bash
node -v
npm -v
appium -v
```

---

### 3️⃣ Instalar **Appium Doctor**
Appium Doctor te ayuda a verificar la configuración del entorno:

```bash
npm install -g appium-doctor
appium-doctor --android
```

Si aparece algún ❌, sigue las recomendaciones que muestre (generalmente variables de entorno o SDK).

---

### 4️⃣ Instalar **Android Studio y SDK Tools**
Descarga Android Studio desde:  
🔗 [https://developer.android.com/studio](https://developer.android.com/studio)

Dentro de Android Studio:
1. Abre **Device Manager**.  
2. Crea un emulador (AVD) con las siguientes características:
   - **Dispositivo:** Medium Phone o Pixel 7  
   - **API Level:** 33 o superior  
   - **Sistema:** Android 13 o superior  
3. Inicia el emulador.

Verifica que esté conectado:
```bash
adb devices
```

Deberías ver algo como:
```
List of devices attached
emulator-5554   device
```

> ⚠️ El identificador (`emulator-5554`) puede variar.  
> Asegúrate de actualizarlo en tu script Ruby:
> ```ruby
> deviceName: 'emulator-5554'
> ```

---

### 5️⃣ Instalar **Appium Inspector** *(opcional pero recomendado)*
Herramienta visual para inspeccionar y ubicar elementos de la interfaz.  
🔗 [https://github.com/appium/appium-inspector/releases](https://github.com/appium/appium-inspector/releases)

---

## 📦 Dependencias Ruby del proyecto

Una vez instalados Ruby y Appium, instala las siguientes **gems** desde la terminal:

```bash
gem install appium_lib
gem install selenium-webdriver
gem install fileutils
```

> ⚠️ Nota:  
> La librería `time` **ya viene integrada en Ruby**, por lo que no es necesario instalarla manualmente.

---

### 📚 Descripción de las librerías utilizadas

| Librería | Tipo | Descripción |
|-----------|------|-------------|
| **appium_lib** | Externa | Permite la comunicación entre Ruby y Appium Server para automatizar la aplicación móvil. |
| **selenium-webdriver** | Externa | Proporciona las funciones de WebDriver para interactuar con elementos de la interfaz de usuario. |
| **fileutils** | Externa | Permite crear carpetas y manipular archivos (usada para guardar reportes y capturas). |
| **time** | Nativa (incluida en Ruby) | Se utiliza para generar marcas de tiempo (`timestamp`) y nombrar archivos y carpetas. |

---

## 📂 Estructura del proyecto

```
MercadoLibre/
│
├── mercadolibre_test.rb          # Script principal de automatización
├── reporte_ml_YYYYMMDD_HHMMSS/   # Carpeta generada automáticamente con capturas y reporte HTML
│   ├── resultados_1.png
│   ├── resultados_2.png
│   └── reporte.html
```

---

## ⚙️ Ejecución del proyecto

1. Abre una terminal y levanta el servidor Appium:
   ```bash
   appium
   ```

2. En otra terminal, navega hasta la carpeta del proyecto y ejecuta:
   ```bash
   ruby mercadolibre_test.rb
   ```

3. El script:
   - Abre la app de **Mercado Libre**  
   - Entra como **visitante**  
   - Busca **“PlayStation 5”**  
   - Aplica el filtro **Condición = Nuevo**  
   - Ordena por **Mayor precio**  
   - Lista los **primeros 5 productos visibles**  
   - Genera un **reporte HTML con capturas de pantalla**

---

## 🖥️ Ejemplo real de salida en consola

```
PS C:\AppiumTests\MercadoLibre> ruby mercadolibre_test.rb
✅ Abriendo aplicación Mercado Libre...
🟡 Aplicando filtro Condición = Nuevo...
✅ Filtro aplicado: Condición = Nuevo
🟡 Desplazando hasta 'Ordenar por'...
✅ Se abrió el menú 'Ordenar por'
✅ Opción 'Mayor precio' seleccionada correctamente.
✅ Orden de mayor precio aplicado exitosamente.
🟡 Exportando jerarquía XML visible...
✅ Archivo generado: reporte_ml_20251107_164531/debug_ui.xml
🟡 Buscando productos visibles...
1. Sony Playstation 5 Slim 1tb – Blanco – $20,999
2. Sony Playstation 5 Slim Digital Astro Y Gt7 1tb – Blanco – $20,999
3. Playstation 5 Pro Playstation 5 Pro Sony 2024 – $20,000
4. Bundle Playstation Digital Con Astrobot + Gran Turismo 7 – $19,997
5. Sony Playstation 5 Slim Digital 1tb Edición 30 Aniversario + Unidad Lectora De Discos Para Ps5. – $19,212
```

---

## 📁 Reporte generado

Después de la ejecución, se crea automáticamente una carpeta con nombre similar a:

```
reporte_ml_20251107_164531/
```

Dentro encontrarás un archivo **`reporte.html`** con:
- Capturas de pantalla por paso.  
- Descripción de la acción realizada.  
- Estado visual del resultado (verde = correcto, rojo = error).  
- Lista de los primeros 5 productos obtenidos.

---

## 💡 Buenas prácticas implementadas

- Uso de `wait_for` para sincronización estable.  
- Capturas automáticas en cada paso con la función `snap`.  
- Generación de reportes HTML con colores de estado (✅ / ❌).  
- Limpieza de texto y precios mediante `clean_price`.  
- Evita duplicados al listar productos.  
- Manejo de errores con `rescue` para mantener la ejecución continua.  

---

## ⚠️ Notas adicionales

- Verifica que **Appium Server** esté corriendo antes de ejecutar el script.  
- Si usas un **dispositivo físico**, activa el **modo desarrollador** y **depuración USB**.  
- Si Appium no se conecta, asegúrate de que el puerto `4723` esté libre.  
- Puedes ajustar `deviceName`, `appPackage` o `appActivity` según tu dispositivo y versión de la app.  

---

## 👩‍💻 Autora

**Paola Brigitte Espinosa Vélez**  
Proyecto de automatización móvil con Ruby + Appium  
📅 Noviembre 2025
