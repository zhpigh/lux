/**
 * LuxLocale.ets — 30-Locale Reactive i18n, RTL Layout & BiDi Isolation Controller.
 *
 * Wraps generated/LuxStrings.ets (30 locales: system + 26 LTR + 3 RTL [ar, fa, he]).
 * Guarantees live locale switching, Direction.Rtl mirroring on root containers,
 * and Unicode LRI/PDI BiDi isolation for technical tokens (IPs/rates/ports/versions).
 *
 * License: MIT OR Apache-2.0
 */

import {
  LuxLocaleCatalog,
  LuxLocaleDirection,
  LuxLocaleInfo,
  LuxStrings,
  LuxStringTier
} from '../generated/LuxStrings';

export {
  LuxLocaleCatalog,
  LuxLocaleDirection,
  LuxLocaleInfo,
  LuxStrings,
  LuxStringTier
} from '../generated/LuxStrings';

export const LUX_LOCALE_CODE_KEY: string = 'lux.locale.code';
export const LUX_SYSTEM_LOCALE_KEY: string = 'lux.locale.system';
export const LUX_IS_RTL_KEY: string = 'lux.locale.isRtl';

export interface LuxLocaleSnapshot {
  readonly requestedCode: string;
  readonly effectiveCode: string;
  readonly bcp47Tag: string;
  readonly isRtl: boolean;
  readonly direction: Direction;
}

export function resolveEffectiveLocale(
  requestedCode: string,
  systemLocale: string = 'zh-Hans'
): string {
  const normalized: string = LuxLocaleCatalog.normalize(requestedCode);
  if (normalized === 'system' || normalized.length === 0) {
    const sysNorm: string = LuxLocaleCatalog.normalize(systemLocale);
    return sysNorm === 'system' || sysNorm.length === 0 ? 'en' : sysNorm;
  }
  return normalized;
}

export function isLuxLocaleRtl(
  requestedCode: string,
  systemLocale: string = 'zh-Hans'
): boolean {
  return LuxLocaleCatalog.isRtl(resolveEffectiveLocale(requestedCode, systemLocale));
}

export function resolveLuxDirection(
  requestedCode: string,
  systemLocale: string = 'zh-Hans'
): Direction {
  return isLuxLocaleRtl(requestedCode, systemLocale) ? Direction.Rtl : Direction.Ltr;
}

export function luxBidiIsolateLtr(text: string): string {
  return LuxStrings.bidiIsolateLtr(text);
}

export function luxStr(
  localeCode: string,
  key: string,
  tier: LuxStringTier = LuxStringTier.Default,
  systemLocale: string = 'zh-Hans'
): string {
  const effective: string = resolveEffectiveLocale(localeCode, systemLocale);
  return LuxStrings.get(effective, key, tier);
}

export function resolveLocaleNativeLabel(
  code: string,
  currentLocale: string,
  systemLocale: string = 'zh-Hans'
): string {
  const normalized: string = LuxLocaleCatalog.normalize(code);
  if (normalized === 'system') {
    return luxStr(currentLocale, 'languageSystem', LuxStringTier.Default, systemLocale);
  }
  const all: readonly LuxLocaleInfo[] = LuxLocaleCatalog.all;
  for (let i = 0; i < all.length; i++) {
    if (all[i].code === normalized) {
      return all[i].nativeName;
    }
  }
  return normalized;
}

export function createLuxLocaleSnapshot(
  requestedCode: string = 'zh-Hans',
  systemLocale: string = 'zh-Hans'
): LuxLocaleSnapshot {
  const effective: string = resolveEffectiveLocale(requestedCode, systemLocale);
  const rtl: boolean = LuxLocaleCatalog.isRtl(effective);
  return {
    requestedCode: LuxLocaleCatalog.normalize(requestedCode),
    effectiveCode: effective,
    bcp47Tag: effective,
    isRtl: rtl,
    direction: rtl ? Direction.Rtl : Direction.Ltr
  };
}

export class LuxLocaleController {
  private localeCode: string = 'zh-Hans';
  private systemLocale: string = 'zh-Hans';

  constructor(initialLocale: string = 'zh-Hans', systemLocale: string = 'zh-Hans') {
    this.localeCode = LuxLocaleCatalog.normalize(initialLocale);
    this.systemLocale = LuxLocaleCatalog.normalize(systemLocale);
    this.syncAppStorage();
  }

  public getSnapshot(): LuxLocaleSnapshot {
    return createLuxLocaleSnapshot(this.localeCode, this.systemLocale);
  }

  public setLocale(code: string): LuxLocaleSnapshot {
    this.localeCode = LuxLocaleCatalog.normalize(code);
    this.syncAppStorage();
    return this.getSnapshot();
  }

  public setSystemLocale(code: string): LuxLocaleSnapshot {
    this.systemLocale = LuxLocaleCatalog.normalize(code);
    this.syncAppStorage();
    return this.getSnapshot();
  }

  public t(key: string, tier: LuxStringTier = LuxStringTier.Default): string {
    return luxStr(this.localeCode, key, tier, this.systemLocale);
  }

  private syncAppStorage(): void {
    const snap: LuxLocaleSnapshot = this.getSnapshot();
    AppStorage.setOrCreate<string>(LUX_LOCALE_CODE_KEY, snap.requestedCode);
    AppStorage.setOrCreate<string>(LUX_SYSTEM_LOCALE_KEY, this.systemLocale);
    AppStorage.setOrCreate<boolean>(LUX_IS_RTL_KEY, snap.isRtl);
  }
}
