//
//  GitXRelativeDateFormatterTests.m
//  GitXTests
//

#import <XCTest/XCTest.h>

#import "GitXRelativeDateFormatter.h"

@interface GitXRelativeDateFormatterTests : XCTestCase
@property (nonatomic, strong) GitXRelativeDateFormatter *formatter;
@end

@implementation GitXRelativeDateFormatterTests

- (void)setUp
{
	[super setUp];
	self.formatter = [[GitXRelativeDateFormatter alloc] init];
}

- (NSString *)stringForDate:(id)value
{
	return [self.formatter stringForObjectValue:value];
}

- (NSDate *)dateByAddingDays:(NSInteger)days to:(NSDate *)date
{
	return [[NSCalendar currentCalendar] dateByAddingUnit:NSCalendarUnitDay value:days toDate:date options:0];
}

- (void)testNonDateValuesAreNotFormatted
{
	XCTAssertNil([self stringForDate:nil]);
	XCTAssertNil([self stringForDate:@"not a date"]);
	XCTAssertNotNil([self stringForDate:[NSDate date]]);
}

- (void)testRecentAndFutureDatesUseTheirRelativeBuckets
{
	XCTAssertEqualObjects([self stringForDate:[NSDate dateWithTimeIntervalSinceNow:60]], @"In the future!");
	XCTAssertEqualObjects([self stringForDate:[NSDate dateWithTimeIntervalSinceNow:-10]], @"seconds ago");
	XCTAssertEqualObjects([self stringForDate:[NSDate dateWithTimeIntervalSinceNow:-59.7]], @"1 minute ago");
	XCTAssertEqualObjects([self stringForDate:[NSDate dateWithTimeIntervalSinceNow:-90]], @"1 minute ago");
	XCTAssertEqualObjects([self stringForDate:[NSDate dateWithTimeIntervalSinceNow:-300]], @"5 minutes ago");
	XCTAssertEqualObjects([self stringForDate:[NSDate dateWithTimeIntervalSinceNow:-5400]], @"1 hour ago");
}

- (void)testOlderDatesUseCalendarDayAndWeekBuckets
{
	NSDate *today = [[NSCalendar currentCalendar] startOfDayForDate:[NSDate date]];
	NSDate *threeDaysAgo = [[self dateByAddingDays:-3 to:today] dateByAddingTimeInterval:12 * 60 * 60];
	NSDate *threeWeeksAgo = [[self dateByAddingDays:-21 to:today] dateByAddingTimeInterval:12 * 60 * 60];

	XCTAssertEqualObjects([self stringForDate:threeDaysAgo], @"3 days ago");
	XCTAssertEqualObjects([self stringForDate:threeWeeksAgo], @"3 weeks ago");
}

@end
