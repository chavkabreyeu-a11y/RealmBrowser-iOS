#import "AppDelegate.h"
#import <Realm/Realm.h>
#import "TORealmBrowserViewController.h"

@interface AppDelegate ()
@property (nonatomic, strong) NSURL *currentRealmURL;
@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [UIColor whiteColor];

    RLMRealm *defaultRealm = [RLMRealm defaultRealm];
    TORealmBrowserViewController *browserController = [[TORealmBrowserViewController alloc] initWithRealm:defaultRealm];
    UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:browserController];

    self.window.rootViewController = navController;
    [self.window makeKeyAndVisible];

    return YES;
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey,id> *)options {
    if (!url) return NO;

    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSURL *documentsURL = [[fileManager URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] lastObject];
    NSURL *destinationURL = [documentsURL URLByAppendingPathComponent:url.lastPathComponent];

    BOOL accessing = [url startAccessingSecurityScopedResource];

    if ([fileManager fileExistsAtPath:destinationURL.path]) {
        [fileManager removeItemAtURL:destinationURL error:nil];
    }

    NSError *copyError = nil;
    [fileManager copyItemAtURL:url toURL:destinationURL error:&copyError];

    if (accessing) {
        [url stopAccessingSecurityScopedResource];
    }

    if (!copyError) {
        self.currentRealmURL = destinationURL;

        RLMRealmConfiguration *config = [RLMRealmConfiguration defaultConfiguration];
        config.fileURL = destinationURL;

        NSError *realmError = nil;
        RLMRealm *realm = [RLMRealm realmWithConfiguration:config error:&realmError];

        if (realm) {
            TORealmBrowserViewController *browserController = [[TORealmBrowserViewController alloc] initWithRealm:realm];

            UIBarButtonItem *exportButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAction
                                                                                          target:self
                                                                                          action:@selector(exportCurrentRealm)];
            browserController.navigationItem.leftBarButtonItem = exportButton;

            UINavigationController *navController = [[UINavigationController alloc] initWithRootViewController:browserController];
            self.window.rootViewController = navController;
        } else {
            NSString *msg = realmError ? realmError.localizedDescription : @"Erro desconhecido ao abrir o banco.";
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Erro ao abrir .realm"
                                                                           message:msg
                                                                    preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self.window.rootViewController presentViewController:alert animated:YES completion:nil];
        }
    }

    return YES;
}

- (void)exportCurrentRealm {
    if (!self.currentRealmURL) return;

    UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:@[self.currentRealmURL]
                                                                             applicationActivities:nil];
    [self.window.rootViewController presentViewController:activityVC animated:YES completion:nil];
}

@end
