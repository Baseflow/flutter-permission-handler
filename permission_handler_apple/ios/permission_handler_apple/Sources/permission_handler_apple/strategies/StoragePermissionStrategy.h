//
//  StoragePermissionStrategy.h
//  permission_handler
//
//  Created by Frank Gregor on 06.11.19.
//

#import <Foundation/Foundation.h>
#import "PermissionStrategy.h"

#if PERMISSION_STORAGE

NS_ASSUME_NONNULL_BEGIN

@interface StoragePermissionStrategy : NSObject <PermissionStrategy>

@end

NS_ASSUME_NONNULL_END

#else

#import "UnknownPermissionStrategy.h"

@interface StoragePermissionStrategy : UnknownPermissionStrategy
@end

#endif
