// Accessibility.framework es de macOS 11. Lo justo para compilar: VoiceOver de 10.5 no pregunta por ello.
#pragma once
#import <Foundation/Foundation.h>
typedef NSInteger AXCustomContentImportance;
enum { AXCustomContentImportanceDefault = 0, AXCustomContentImportanceHigh = 1 };
@interface AXCustomContent : NSObject
@property(readonly, copy) NSString* label;
@property(readonly, copy) NSString* value;
@property AXCustomContentImportance importance;
+ (instancetype)customContentWithLabel:(NSString*)l value:(NSString*)v;
@end
@protocol AXCustomContentProvider <NSObject>
@property(retain) NSArray* accessibilityCustomContent;
@end
