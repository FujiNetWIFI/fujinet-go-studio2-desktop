/*
 * Studio2SettingsWindow -- the Settings window: Machine, Display, Audio, Input and FujiNet.
 * See SettingsWindow.m, and settings/ for what every machine shares.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#pragma once

#import "settings/SettingsPanes.h"

#include "studio2session.h"

@interface Studio2SettingsWindow : FujiSettingsPanes
- (instancetype)initWithSession:(studio2session *)session;

/* Import BIOS: asks for a file and imports it. Whether one was. */
@property (nonatomic, copy) BOOL (^onImportBios)(void);

/* An import changed what is shown. */
- (void)refreshMachine;
@end
