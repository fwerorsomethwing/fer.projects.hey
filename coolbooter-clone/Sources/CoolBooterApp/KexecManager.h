#import <Foundation/Foundation.h>

/*
 * KexecManager
 *
 * Envoltorio de alto nivel sobre el binario `kloader`, parte del proyecto
 * open source ios-kexec-utils (https://github.com/coolstar/ios-kexec-utils),
 * que ya implementa el mecanismo real de kexec para dispositivos 32-bit
 * jailbreak. Esta clase NO reimplementa el exploit ni el kexec en sí — solo
 * localiza el kernel/ramdisk del volumen secundario y delega la ejecución en
 * el binario `kloader`, igual que hace CoolBooter.
 *
 * Debes colocar un binario `kloader` compilado desde ios-kexec-utils en
 * ./bin/kloader dentro del bundle de la app (ver docs/BUILD.md).
 */
@interface KexecManager : NSObject

+ (instancetype)sharedManager;

/// Comprueba si el binario kloader está presente y es ejecutable.
- (BOOL)isKloaderAvailable;

/// Realiza kexec hacia el kernel indicado, pasando el device-tree y ramdisk
/// del volumen secundario. Esto reemplaza el kernel en ejecución sin apagar
/// el dispositivo (equivalente a lo que hace CoolBooter al "cambiar" de OS).
- (void)kexecToKernelPath:(NSString *)kernelPath
             deviceTreePath:(NSString *)dtPath
                 ramdiskPath:(NSString *)ramdiskPath
                  bootArgs:(NSString *)bootArgs
                completion:(void (^)(BOOL success, NSString *log))completion;

@end
