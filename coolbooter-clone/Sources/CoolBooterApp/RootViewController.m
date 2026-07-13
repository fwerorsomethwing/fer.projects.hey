#import "RootViewController.h"
#import "PartitionManager.h"
#import "KexecManager.h"

typedef NS_ENUM(NSInteger, CBRow) {
    CBRowFreeSpace = 0,
    CBRowCreateVolume,
    CBRowRemoveVolume,
    CBRowBootSecondary,
    CBRowCount
};

@interface RootViewController ()
@property (nonatomic, copy) NSString *logText;
@end

@implementation RootViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"CoolBooter Clone";
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"cell"];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return CBRowCount;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"cell" forIndexPath:indexPath];
    switch (indexPath.row) {
        case CBRowFreeSpace: {
            unsigned long long freeMB = [[PartitionManager sharedManager] freeSpaceBytes] / (1024 * 1024);
            cell.textLabel.text = [NSString stringWithFormat:@"Espacio libre: %llu MB", freeMB];
            break;
        }
        case CBRowCreateVolume:
            cell.textLabel.text = @"Crear volumen secundario (2048 MB)";
            break;
        case CBRowRemoveVolume:
            cell.textLabel.text = @"Eliminar volumen secundario";
            break;
        case CBRowBootSecondary:
            cell.textLabel.text = @"Arrancar OS secundario (kexec)";
            break;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    switch (indexPath.row) {
        case CBRowCreateVolume: [self handleCreateVolume]; break;
        case CBRowRemoveVolume: [self handleRemoveVolume]; break;
        case CBRowBootSecondary: [self handleBootSecondary]; break;
        default: break;
    }
}

#pragma mark - Actions

- (void)handleCreateVolume {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Crear volumen"
                                                                     message:@"Se creará un volumen de 2048 MB para la segunda instalación de iOS."
                                                              preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Continuar" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        [[PartitionManager sharedManager] createSecondaryVolumeWithSizeMB:2048
            progress:^(NSString *statusLine) {
                NSLog(@"[CoolBooterClone] %@", statusLine);
            }
            completion:^(BOOL success, NSString *log) {
                [self showResultAlert:success message:log];
                [self.tableView reloadData];
            }];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)handleRemoveVolume {
    [[PartitionManager sharedManager] removeSecondaryVolumeWithCompletion:^(BOOL success, NSString *log) {
        [self showResultAlert:success message:log];
        [self.tableView reloadData];
    }];
}

- (void)handleBootSecondary {
    if (![[KexecManager sharedManager] isKloaderAvailable]) {
        [self showResultAlert:NO message:@"kloader no está presente en bin/kloader. Compílalo desde ios-kexec-utils (ver docs/BUILD.md) antes de continuar."];
        return;
    }

    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Arrancar OS secundario"
                                                                     message:@"Esto reemplazará el kernel en ejecución (kexec). Cierra el resto de apps antes de continuar."
                                                              preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Arrancar" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        NSString *kernel  = @"/var/mobile/CoolBooterClone/secondary_os/System/Library/Caches/com.apple.kernelcaches/kernelcache";
        NSString *dt      = @"/var/mobile/CoolBooterClone/secondary_os/System/Library/Caches/com.apple.factorydata/DeviceTree.dtb";
        NSString *ramdisk = @""; // opcional según versión de iOS

        [[KexecManager sharedManager] kexecToKernelPath:kernel
                                            deviceTreePath:dt
                                                ramdiskPath:ramdisk
                                                 bootArgs:@"-v"
                                               completion:^(BOOL success, NSString *log) {
            [self showResultAlert:success message:log];
        }];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)showResultAlert:(BOOL)success message:(NSString *)message {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:success ? @"Listo" : @"Error"
                                                                     message:message
                                                              preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
