# BUILD.md — Compilar CoolBooter Clone

Este proyecto usa [Theos](https://theos.dev/) para compilar una app iOS que se
instala en un dispositivo **jailbreak 32-bit** (iPhone 4 – iPhone 5, iPad 2-4,
iPod touch 5G) para hacer dual-boot vía kexec, igual que el CoolBooter
original.

## 1. Requisitos

- Linux o macOS con [Theos](https://theos.dev/) instalado
- Toolchain iOS para Theos (`ios-toolchain` con SDK 32-bit, ver docs de Theos)
- Un dispositivo jailbreak compatible para probar (ver lista de CoolBooter:
  iPhone 4/4s/5/5c, iPad 2/3/4, iPod touch 5G)
- El código fuente de **ios-kexec-utils** (proyecto open source original en el
  que se basa CoolBooter): https://github.com/coolstar/ios-kexec-utils

## 2. Compilar `kloader`

`kloader` es el binario que realmente ejecuta el kexec — es el componente
central que ya usa el CoolBooter original y **no se reimplementa aquí**,
se compila desde su repo:

```bash
git clone https://github.com/coolstar/ios-kexec-utils.git
cd ios-kexec-utils
make       # requiere el toolchain de Theos configurado (armv7)
```

Copia el binario resultante a `bin/kloader` dentro de este repo antes de
empaquetar la app:

```bash
mkdir -p bin
cp ios-kexec-utils/kloader bin/kloader
```

## 3. Compilar la app

```bash
export THEOS=/ruta/a/theos
make package FINALPACKAGE=1
```

Esto genera un `.deb` en la carpeta `packages/`, listo para instalar vía
Cydia/Sileo o con `dpkg -i` directamente en el dispositivo (por SSH).

## 4. Instalar en el dispositivo

```bash
scp packages/com.tuusuario.coolbooterclone_0.1.0_iphoneos-arm.deb root@<ip-del-dispositivo>:/tmp/
ssh root@<ip-del-dispositivo> "dpkg -i /tmp/com.tuusuario.coolbooterclone_0.1.0_iphoneos-arm.deb"
```

## 5. Notas de seguridad y alcance

- Este proyecto **no contiene ningún exploit de jailbreak**. Asume que el
  dispositivo ya está jailbreak (tfp0 disponible) y que estás instalando el
  paquete en un dispositivo de tu propiedad.
- `kloader` viene de un proyecto open source ya existente y ampliamente
  documentado en la comunidad de jailbreak; este repo solo aporta la capa de
  UI y de gestión de particiones/volúmenes sobre él.
- Solo funciona en dispositivos 32-bit con firmwares públicamente firmados o
  con blobs SHSH guardados para la versión secundaria que quieras instalar.
