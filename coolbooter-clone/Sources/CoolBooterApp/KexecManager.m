#import "KexecManager.h"

#define KLOADER_PATH @"/Applications/CoolBooterClone.app/bin/kloader"

@implementation KexecManager

+ (instancetype)sharedManager {
    static KexecManager *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[KexecManager alloc] init];
    });
    return shared;
}

- (BOOL)isKloaderAvailable {
    return [[NSFileManager defaultManager] isExecutableFileAtPath:KLOADER_PATH];
}

- (void)kexecToKernelPath:(NSString *)kernelPath
             deviceTreePath:(NSString *)dtPath
                 ramdiskPath:(NSString *)ramdiskPath
                  bootArgs:(NSString *)bootArgs
                completion:(void (^)(BOOL success, NSString *log))completion {

    if (![self isKloaderAvailable]) {
        completion(NO, @"kloader no encontrado. Compílalo desde ios-kexec-utils y colócalo en bin/kloader (ver docs/BUILD.md).");
        return;
    }

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSTask *task = [[NSTask alloc] init];
        task.launchPath = KLOADER_PATH;

        NSMutableArray *args = [NSMutableArray arrayWithArray:@[kernelPath]];
        if (dtPath.length) [args addObjectsFromArray:@[@"-d", dtPath]];
        if (ramdiskPath.length) [args addObjectsFromArray:@[@"-r", ramdiskPath]];
        if (bootArgs.length) [args addObjectsFromArray:@[@"-c", bootArgs]];
        task.arguments = args;

        NSPipe *pipe = [NSPipe pipe];
        task.standardOutput = pipe;
        task.standardError = pipe;

        @try {
            [task launch];
            [task waitUntilExit];
        } @catch (NSException *ex) {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(NO, ex.reason ?: @"Excepción desconocida al lanzar kloader.");
            });
            return;
        }

        NSData *data = [[pipe fileHandleForReading] readDataToEndOfFile];
        NSString *log = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];

        dispatch_async(dispatch_get_main_queue(), ^{
            // Si kloader tiene éxito, el kernel actual es reemplazado y este
            // proceso normalmente nunca retorna (el dispositivo "reinicia"
            // hacia el nuevo kernel). Si llegamos aquí, algo falló.
            completion(NO, log ?: @"kloader finalizó sin reemplazar el kernel (posible fallo).");
        });
    });
}

@end
