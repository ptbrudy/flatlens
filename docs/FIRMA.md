# Firma del APK

Android solo actualiza una app si el APK nuevo lleva la misma firma que el
instalado. Sin una clave propia, cada compilación de GitHub Actions usa una
distinta y para actualizar hay que desinstalar, lo que **borra los pisos y las
fotos** del móvil.

Se configura una vez.

## 1. Crear la clave

En tu ordenador, con Java instalado:

```bash
keytool -genkeypair -v -keystore release.jks -alias flatlens \
  -keyalg RSA -keysize 2048 -validity 10000
```

Guarda `release.jks` y su contraseña en un gestor de contraseñas. Si los
pierdes, no podrás volver a publicar actualizaciones. No los subas al
repositorio (`.gitignore` ya los excluye).

## 2. Convertirla a texto

- macOS: `base64 -i release.jks | pbcopy`
- Linux: `base64 -w0 release.jks`
- Windows (PowerShell):
  `[Convert]::ToBase64String([IO.File]::ReadAllBytes("release.jks")) | Set-Clipboard`

## 3. Guardarla en GitHub

En el repositorio: **Settings > Secrets and variables > Actions > New
repository secret**. Crea estos cuatro:

| Nombre | Valor |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | El texto del paso 2 |
| `ANDROID_KEYSTORE_PASSWORD` | La contraseña del almacén |
| `ANDROID_KEY_ALIAS` | `flatlens` |
| `ANDROID_KEY_PASSWORD` | La misma contraseña, salvo que pusieras otra |

La siguiente compilación ya saldrá firmada. La primera vez que instales un APK
con la clave nueva tendrás que desinstalar el anterior: crea antes una copia en
**Ajustes > Copia de seguridad**.

## Compilar en tu ordenador

Copia `release.jks` en `android/` y crea `android/key.properties`:

```properties
storeFile=release.jks
storePassword=...
keyAlias=flatlens
keyPassword=...
```
