//
//  AndroidOnlyPermissionStrategy.h
//  permission_handler_apple
//

#import "UnknownPermissionStrategy.h"

// Never inherit from this class for a permission that is disabled by its PERMISSION_* macro: that
// would report a permission iOS does protect as granted. Use UnknownPermissionStrategy for those.
@interface AndroidOnlyPermissionStrategy : UnknownPermissionStrategy
@end
