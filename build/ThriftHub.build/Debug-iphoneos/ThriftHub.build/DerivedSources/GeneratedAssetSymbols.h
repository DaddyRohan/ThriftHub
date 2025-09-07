#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.AR.ThriftHub";

/// The "ThriftAccentColor" asset catalog color resource.
static NSString * const ACColorNameThriftAccentColor AC_SWIFT_PRIVATE = @"ThriftAccentColor";

/// The "ThriftBackgroundColor" asset catalog color resource.
static NSString * const ACColorNameThriftBackgroundColor AC_SWIFT_PRIVATE = @"ThriftBackgroundColor";

/// The "ThriftPrimaryColor" asset catalog color resource.
static NSString * const ACColorNameThriftPrimaryColor AC_SWIFT_PRIVATE = @"ThriftPrimaryColor";

/// The "ThriftSecondaryColor" asset catalog color resource.
static NSString * const ACColorNameThriftSecondaryColor AC_SWIFT_PRIVATE = @"ThriftSecondaryColor";

/// The "ThriftTextColor" asset catalog color resource.
static NSString * const ACColorNameThriftTextColor AC_SWIFT_PRIVATE = @"ThriftTextColor";

#undef AC_SWIFT_PRIVATE
