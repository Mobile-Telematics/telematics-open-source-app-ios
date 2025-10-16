//
//  FullScreenImageViewController.m
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 10/03/2025.
//  Copyright © 2025 DATA MOTION PTE. LTD. All rights reserved.
//

#import "FullScreenImageViewController.h"

@interface FullScreenImageViewController ()

@property (nonatomic, strong) UIImageView *imageView;

@end

@implementation FullScreenImageViewController

- (instancetype)initWithImage:(UIImage *)image {
    self = [super init];
    if (self) {
        self.modalPresentationStyle = UIModalPresentationFullScreen;
        
        _imageView = [[UIImageView alloc] initWithImage:image];
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        _imageView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.view.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.imageView];

    // Устанавливаем constraints для растягивания картинки на весь экран
    [NSLayoutConstraint activateConstraints:@[
        [self.imageView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.imageView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.imageView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.imageView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];
}

@end
