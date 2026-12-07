#import <FlutterMacOS/FlutterMacOS.h>

@class PermissionManager;

@interface PermissionHandlerPlugin : NSObject<FlutterPlugin>
- (instancetype)initWithPermissionManager:(PermissionManager *)permissionManager;
@end
