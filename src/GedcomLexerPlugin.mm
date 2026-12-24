// GedcomLexerPlugin.mm — GEDCOM lexer plugin for Nextpad++, macOS port.
// Original Windows plugin: Copyright (C) 2014 Stanley Mitchell
// <http://www.genapps.net>, GPL v2 (see LICENSE).
//
// The lexer (src/Lexer.cpp, upstream code) is registered by the HOST:
// Nextpad++ 1.1.5's NppExternalLexerManager probes the Lexilla exports below
// and reads plugins/Config/GedcomLexer.xml (shipped in the install zip's
// top-level Config/ entry). Hosts before 1.1.5 have no external-lexer support
// and refuse lexer plugins — catalog npp-min is 1.1.5, no degraded mode.
//
// The Windows build's config machinery (embedded default XML written on
// first run, .last backup merge behind #if 0, repair MessageBoxes) collapses
// to: ship the real Config/GedcomLexer.xml, and re-copy it only when MISSING
// so the user's Style Configurator edits survive. The Win32 About dialog is
// an NSAlert.

#include "NppPluginInterfaceMac.h"
#include "Scintilla.h"
#include <cassert>
#include <cstdint>
#include <string>
#include "ILexer.h"
#include "LexerModule.h"   // Lexilla::LexerFactoryFunction
#import <Cocoa/Cocoa.h>

#include <dlfcn.h>
#include <sys/stat.h>
#include <cstring>
#include <string>

static const char *PLUGIN_NAME = "GedcomLexer";

static NppData g_npp;
static FuncItem g_funcItems[1];

namespace GedcomLexer {
extern Lexilla::LexerFactoryFunction GetLexerFactoryByIndex(int index);
}

/* ---- Lexilla exports (the host's NppExternalLexerManager loads these) ---- */
extern "C" {

NPP_EXPORT int GetLexerCount()
{
    return 1;
}

NPP_EXPORT void GetLexerName(unsigned int index, char *name, int buflength)
{
    if (index == 0 && name && buflength > 0) {
        strncpy(name, "GEDCOM", (size_t)buflength - 1);
        name[buflength - 1] = '\0';
    }
}

NPP_EXPORT Lexilla::LexerFactoryFunction GetLexerFactory(unsigned int index)
{
    return GedcomLexer::GetLexerFactoryByIndex((int)index);
}

NPP_EXPORT Scintilla::ILexer5 *CreateLexer(const char *name)
{
    if (name && strcmp(name, "GEDCOM") == 0) {
        Lexilla::LexerFactoryFunction lff = GedcomLexer::GetLexerFactoryByIndex(0);
        if (lff != nullptr)
            return (Scintilla::ILexer5 *)(*lff)();
    }
    return nullptr;
}

} /* extern "C" */

/* ---- plugin shell ---- */

static void showAbout()
{
    @autoreleasepool {
        NSAlert *a = [[NSAlert alloc] init];
        a.alertStyle = NSAlertStyleInformational;
        a.messageText = @"GedcomLexer";
        a.informativeText =
            @"GedcomLexer v1.0.0 (macOS)\n\n"
            @"Syntax highlighting for GEDCOM genealogy files (.ged): level, "
            @"xref id, tag, pointer, value and escape tokens, grammar-error "
            @"highlighting, and record folding (outline mode).\n\n"
            @"Styles: Settings → Style Configurator → GEDCOM.\n"
            @"Requires Nextpad++ 1.1.5 or newer.\n\n"
            @"Original plugin © 2014 Stanley Mitchell, GPL v2.\n"
            @"http://www.genapps.net";
        [a addButtonWithTitle:@"OK"];
        [a runModal];
    }
}

// plugins/Config/GedcomLexer.xml is load-bearing (the host refuses a lexer
// plugin without it). Release zips ship it; re-copy only when missing.
static void ensureConfigXml()
{
    char dir[2048] = {0};
    g_npp._sendMessage(g_npp._nppHandle, NPPM_GETPLUGINSCONFIGDIR,
                       (uintptr_t)sizeof(dir), (intptr_t)dir);
    if (!dir[0])
        return;
    std::string dest = std::string(dir) + "/GedcomLexer.xml";
    struct stat st {};
    if (stat(dest.c_str(), &st) == 0)
        return;
    Dl_info info;
    if (!dladdr((const void *)&PLUGIN_NAME, &info) || !info.dli_fname)
        return;
    std::string src(info.dli_fname);
    size_t slash = src.find_last_of('/');
    if (slash == std::string::npos)
        return;
    src.resize(slash);
    src += "/resources/GedcomLexer.xml";
    @autoreleasepool {
        [[NSFileManager defaultManager]
            copyItemAtPath:[NSString stringWithUTF8String:src.c_str()]
                    toPath:[NSString stringWithUTF8String:dest.c_str()]
                     error:nil];
    }
}

extern "C" {

NPP_EXPORT void setInfo(NppData data)
{
    g_npp = data;
    ensureConfigXml();
}

NPP_EXPORT const char *getName()
{
    return PLUGIN_NAME;
}

NPP_EXPORT FuncItem *getFuncsArray(int *count)
{
    memset(g_funcItems, 0, sizeof(g_funcItems));
    strncpy(g_funcItems[0]._itemName, "About...", NPP_MENU_ITEM_SIZE - 1);
    g_funcItems[0]._pFunc = showAbout;
    *count = 1;
    return g_funcItems;
}

NPP_EXPORT void beNotified(SCNotification *)
{
    // The host drives the lexer; nothing to do. (The Windows build only
    // traced READY/SHUTDOWN and saved a .last backup used by disabled code.)
}

NPP_EXPORT intptr_t messageProc(uint32_t, uintptr_t, intptr_t)
{
    return 1;
}

} /* extern "C" */
