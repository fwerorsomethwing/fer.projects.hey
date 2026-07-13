#import "PartitionManager.h"
#import <sys/statvfs.h>

#define SECONDARY_MOUNT_POINT @"/var/mobile/CoolBooterClone/secondary_os"
#define SECONDARY_IMAGE_PATH  @"/var/mobile/CoolBooterClone/secondary_os.dmg"

@implementation PartitionManager

+ (instancetype)sharedManager {
    static PartitionManager *shared;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        shared = [[PartitionManager alloc] init];
    });
    return shared;
}

- (unsigned long long)freeSpaceBytes {
    struct statvfs stat;
    if (statvfs("/var", &stat) != 0) return 0;
    return (unsigned long long)stat.f_bavail * (unsigned long long)stat.f_frsize;
}

- (void)runTaskWithLaunchPath:(NSString *)path
                     arguments:(NSArray<NSString *> *)args
                      progress:(ProgressBlock)progress
                    completion:(void (^)(int status, NSString *log))completion {

    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSTask *task = [[NSTask alloc] init];
        task.launchPath = path;
        task.arguments = args;

        NSPipe *pipe = [NSPipe pipe];
        task.standardOutput = pipe;
        task.standardError = pipe;

        NSMutableString *fullLog = [NSMutableString string];
        NSFileHandle *fh = [pipe fileHandleForReading];

        fh.readabilityHandler = ^(NSFileHandle *handle) {
            NSData *data = [handle availableData];
            if (data.length) {
                NSString *chunk = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
                [fullLog appendString:chunk];
                if (progress) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        progress(chunk);
                    });
                }
            }
        };

        @try {
            [task launch];
            [task waitUntilExit];
        } @catch (NSException *ex) {
            [fullLog appendFormat:@"\nEXCEPTION: %@", ex.reason];
        }

        fh.readabilityHandler = nil;

        int status = task.terminationStatus;
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(status, fullLog);
        });
    });
}

- (void)createSecondaryVolumeWithSizeMB:(NSUInteger)sizeMB
                                progress:(ProgressBlock)progress
                              completion:(CompletionBlock)completion {

    NSFileManager *fm = [NSFileManager defaultManager];
    [fm createDirectoryAtPath:@"/var/mobile/CoolBooterClone" withIntermediateDirectories:YES attributes:nil error:nil];

    if (progress) progress(@"Creando imagen de disco (dd)...\n");

    // 1. Crear archivo de imagen del tamaño solicitado (equivalente a
    //    particionar): usamos dd sobre un archivo plano montado como HFS+,
    //    en vez de repartir el disco físico real, para evitar tocar el
    //    esquema de particiones GPT del dispositivo (más seguro y reversible).
    [self runTaskWithLaunchPath:@"/usr/bin/dd"
                       arguments:@[
                           [NSString stringWithFormat:@"if=/dev/zero"],
                           [NSString stringWithFormat:@"of=%@", SECONDARY_IMAGE_PATH],
                           @"bs=1m",
                           [NSString stringWithFormat:@"count=%lu", (unsigned long)sizeMB]
                       ]
                        progress:progress
                      completion:^(int status, NSString *log) {
        if (status != 0) {
            completion(NO, log);
            return;
        }

        if (progress) progress(@"Formateando volumen (newfs_hfs)...\n");

        [self runTaskWithLaunchPath:@"/sbin/newfs_hfs"
                           arguments:@[SECONDARY_IMAGE_PATH]
                            progress:progress
                          completion:^(int status2, NSString *log2) {
            if (status2 != 0) {
                completion(NO, log2);
                return;
            }

            [fm createDirectoryAtPath:SECONDARY_MOUNT_POINT withIntermediateDirectories:YES attributes:nil error:nil];

            if (progress) progress(@"Volumen secundario creado y formateado.\n");
            completion(YES, [log stringByAppendingString:log2]);
        }];
    }];
}

- (void)removeSecondaryVolumeWithCompletion:(CompletionBlock)completion {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSError *err;
    [fm removeItemAtPath:SECONDARY_IMAGE_PATH error:&err];
    [fm removeItemAtPath:SECONDARY_MOUNT_POINT error:nil];
    completion(err == nil, err ? err.localizedDescription : @"Eliminado correctamente.");
}

@end
