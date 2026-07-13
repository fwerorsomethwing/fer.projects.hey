#import <Foundation/Foundation.h>

typedef void (^ProgressBlock)(NSString *statusLine);
typedef void (^CompletionBlock)(BOOL success, NSString *log);

/*
 * PartitionManager
 *
 * Envoltorio sobre utilidades de línea de comandos ya presentes en un
 * dispositivo jailbreak (fdisk/newfs_hfs/mount vía MobileTerminal-style
 * binarios instalados por Cydia, o herramientas propias empaquetadas en
 * /Applications/CoolBooterClone.app/bin/). Esta clase NO implementa ningún
 * exploit: asume que el proceso ya corre con privilegios de root gracias al
 * jailbreak existente en el dispositivo (tfp0 / entitlements de Cydia
 * Substrate), igual que hace el CoolBooter original.
 */
@interface PartitionManager : NSObject

+ (instancetype)sharedManager;

/// Comprueba espacio libre disponible en /var (o punto de montaje relevante)
- (unsigned long long)freeSpaceBytes;

/// Crea una partición/volumen secundario del tamaño indicado (en MB) para
/// alojar la segunda instalación de iOS. Ejecuta las herramientas de disco
/// vía NSTask y reporta progreso línea a línea.
- (void)createSecondaryVolumeWithSizeMB:(NSUInteger)sizeMB
                                progress:(ProgressBlock)progress
                              completion:(CompletionBlock)completion;

/// Elimina un volumen secundario previamente creado.
- (void)removeSecondaryVolumeWithCompletion:(CompletionBlock)completion;

@end
