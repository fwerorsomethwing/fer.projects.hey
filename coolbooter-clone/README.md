# CoolBooter Clone

Utilidad de dual-boot para dispositivos iOS **32-bit jailbreak**, inspirada
en [CoolBooter](https://coolbooter.com/) de Jenna Ionetz y Trevor Schmitt.
Permite instalar una segunda copia de iOS en el mismo dispositivo y
alternar entre ambas mediante kexec, sin necesidad de restaurar.

A diferencia de un "kit de Linux", esta app **corre directamente en el
dispositivo jailbreak** (como la CoolBooter original), ya que el mecanismo
de kexec necesita ejecutarse con privilegios de root sobre el propio
dispositivo.

## Arquitectura

```
coolbooter-clone/
├── Makefile                    # Build Theos
├── Resources/
│   └── Info.plist
├── Sources/CoolBooterApp/
│   ├── AppDelegate.m
│   ├── RootViewController.h/.m # UI principal
│   ├── PartitionManager.h/.m   # Crear/eliminar volumen para la 2ª iOS
│   └── KexecManager.h/.m       # Envoltorio sobre el binario kloader
├── layout/DEBIAN/control       # Metadata del paquete Cydia (.deb)
├── bin/kloader                 # (no incluido) binario de ios-kexec-utils
└── docs/BUILD.md               # Cómo compilar todo
```

## Cómo funciona

1. **PartitionManager** crea un volumen/imagen para alojar la segunda
   instalación de iOS (sin tocar el esquema de particiones físico del
   dispositivo, usando una imagen de disco montable — más seguro y
   reversible que reparticionar).
2. El usuario instala manualmente (o vía un IPSW extraído) la segunda copia
   de iOS dentro de ese volumen.
3. **KexecManager** invoca `kloader` (de
   [ios-kexec-utils](https://github.com/coolstar/ios-kexec-utils), el mismo
   componente que usa el CoolBooter original) para hacer kexec al kernel de
   esa segunda instalación, logrando el efecto de "dual boot" sin reiniciar
   por completo el dispositivo.

Este repo **no reimplementa el exploit de kexec** — se apoya en el proyecto
open source ya existente para esa parte, igual que hace la herramienta
original. Ver [`docs/BUILD.md`](docs/BUILD.md) para instrucciones completas
de compilación e instalación.

## Requisitos

- Dispositivo iOS 32-bit ya jailbreak (iPhone 4–5c, iPad 2–4, iPod touch 5G)
- [Theos](https://theos.dev/) para compilar
- `kloader` compilado desde ios-kexec-utils (ver `docs/BUILD.md`)

## Estado del proyecto

Scaffold inicial funcional a nivel de estructura y UI. Pendiente de pulir:

- Selector de IPSW/versión para la segunda instalación desde la propia app
- Extracción automática de kernelcache/DeviceTree del IPSW secundario
- Manejo de untethering (boot directo a la OS secundaria sin interacción)
- Soporte de protected volumes en iOS 9+ (data protection)

## Licencia

Añade aquí la licencia que prefieras para tu repo (MIT, GPL, etc).
