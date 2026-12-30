//
//  PhonePermissionStrategy.h
//  permission_handler
//
//  Created by Sebastian Roth on 5/20/19.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "PermissionStrategy.h"

#if PERMISSION_PHONE

NS_ASSUME_NONNULL_BEGIN

@interface PhonePermissionStrategy : NSObject<PermissionStrategy>

@end

NS_ASSUME_NONNULL_END

#else

#import "UnknownPermissionStrategy.h"

@interface PhonePermissionStrategy : UnknownPermissionStrategy
@end

#endif
