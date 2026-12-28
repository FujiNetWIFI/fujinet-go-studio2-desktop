/*
 * Studio2SettingsWindow -- see SettingsWindow.h.
 *
 * Same keys and defaults as the other frontends' Preferences, so a machine
 * configured in one comes up the same in another. The analog stick, the picture
 * and the volume apply at once; the BIOS choice power-cycles the machine, and
 * audio, gamepads and FujiNet on or off restart the session, when the window
 * closes (studio2session_restart does whichever the changes need).
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

#import "SettingsWindow.h"

#import "help/HelpWindow.h"

#include <string.h>

FUJI_SETTINGS_STORE(store, studio2session);
FUJI_SETTINGS_PADS(pads, studio2session);

@implementation Studio2SettingsWindow {
    studio2session *_session;
    NSTextField *_bios;
    NSGridRow *_biosNote;
}

+ (NSArray<NSString *> *)paneNames
{
    return @[ @"Machine", @"Display", @"Audio", @"Input", @"FujiNet" ];
}

- (instancetype)initWithSession:(studio2session *)session
{
    self = [super initWithSession:session store:&store pads:&pads];
    if (!self) return nil;
    _session = session;
    return self;
}

- (NSButton *)helpButton { return STUDIO2HelpButton(nil); }
- (void)setHelpContext:(NSString *)context { STUDIO2SetHelpContext(self.window, context); }
- (void)resetBindings { studio2session_bindings_reset(_session); }

- (void)set:(NSString *)key value:(int)value
{
    if ([key isEqual:@"analog_joystick"]) studio2session_set_analog(_session, value);
    else if ([key isEqual:@"volume"]) studio2session_set_volume(_session, value);
    else [super set:key value:value];
}

/* ---- Machine ------------------------------------------------------------- */

/* Which images are imported, or that none is and what that means. */
- (void)refreshMachine
{
    if (!self.built) return;
    BOOL any = NO, whole = NO, system = NO;
    for (int i = 0; i < studio2session_bios_count(); i++) {
        const studio2_bios_info *info = studio2session_bios_info(i);
        if (!info || !studio2session_bios_available(_session, i)) continue;
        any = YES;
        if (!strcmp(info->name, "studio2")) whole = YES;
        else if (!strcmp(info->name, "system")) system = YES;
    }
    NSString *text = @"Imported (MAME's 512-byte ROMs)", *note = @"Import BIOS replaces it.";
    if (!studio2session_have_bios(_session)) {
        text = @"Not imported";
        note = @"CONFIG and FujiNet apps run without it. Games need it.";
    } else if (whole) {
        text = @"Imported (2K set)";
    } else if (system) {
        text = @"Imported (1K system ROM)";
    } else if (!any) {
        text = @"Built in";
        note = @"The RCA BIOS, which is public domain. Import BIOS overrides it.";
    }
    _bios.stringValue = text;
    [FujiSettingsForm setNote:_biosNote text:note];
    [self fitWindow];
}

- (void)importBios:(id)sender
{
    (void)sender;
    if (!_onImportBios || !_onImportBios()) return;
    self.wantsRestart = YES;
    [self refreshMachine];
}

- (NSView *)buildMachinePane
{
    FujiSettingsForm *form = [self form];
    _bios = [NSTextField labelWithString:@""];
    [form addLabel:@"BIOS" control:_bios];
    _biosNote = [form addNote:@""];
    [form addButtons:@[
        [NSButton buttonWithTitle:@"Import BIOS\u2026" target:self action:@selector(importBios:)] ]];
    [form beginGroup];
    [form addLabel:nil control:[self box:@"Use the BIOS" key:@"use_bios" fallback:1]];
    [form addNote:@"Off, the app's own stand-in always runs: CONFIG and FujiNet apps, but no games."];
    [form beginGroup];
    [form addNote:@"These power-cycle the console when this window closes."];
    return form;
}

/* ---- the others ---------------------------------------------------------- */

- (NSView *)buildDisplayPane
{
    FujiSettingsForm *form = [self form];
    [self addAspects:@[ @"TV (4:3)", @"Square pixels" ] key:@"aspect" smooth:@"smooth" into:form];
    [form addNote:@"These apply at once. They are in the View menu too."];
    return form;
}

- (NSView *)buildInputPane
{
    FujiSettingsForm *form = [self form];
    [form addLabel:nil control:[self box:@"Enable gamepads" key:@"enable_gamepad" fallback:1]];
    [form addNote:@"Restarts the session when this window closes."];
    [form beginGroup];
    [self addPads:@[ @"Automatic", @"Keypad A", @"Keypad B" ] label:@"Plays on" into:form];
    [form addLabel:nil control:[self box:@"Analog sticks steer too" key:@"analog_joystick" fallback:1]];
    [form addNote:@"These apply at once."];
    [form beginGroup];
    [self addControlsInto:form];
    return form;
}

- (NSView *)buildPane:(NSString *)name
{
    if ([name isEqual:@"Machine"]) return [self buildMachinePane];
    if ([name isEqual:@"Display"]) return [self buildDisplayPane];
    if ([name isEqual:@"Audio"]) return [self audioPaneWithVolume:YES];
    if ([name isEqual:@"Input"]) return [self buildInputPane];
    return [self fujiNetPane:@"127.0.0.1:11518"];
}

- (void)panesBuilt
{
    [super panesBuilt];
    [self refreshMachine];
}
@end
