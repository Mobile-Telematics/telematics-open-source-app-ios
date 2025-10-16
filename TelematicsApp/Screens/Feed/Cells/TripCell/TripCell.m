//
//  TripCell.m
//  TelematicsApp
//
//  Created by DATA MOTION PTE. LTD. on 11.09.21.
//  Copyright © 2021 DATA MOTION PTE. LTD. All rights reserved.
//

#import "TripCell.h"

@interface TripCell ()

@end

@implementation TripCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Если IBAction не привязан в Interface Builder, раскомментируйте строку ниже,
    // чтобы гарантировать вызов обработчика нажатия:
    // [self.driverBtn addTarget:self action:@selector(driverButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
}

- (IBAction)driverButtonTapped:(id)sender {
    if (self.driverButtonTapHandler) {
        self.driverButtonTapHandler();
    }
}

@end
