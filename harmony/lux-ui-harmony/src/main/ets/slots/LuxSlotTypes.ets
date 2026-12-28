/**
 * LuxSlotTypes.ets — Unified Native Slot Contracts for HarmonyOS NEXT (7 Apps).
 *
 * Maps Sovereign Suite apps (mgo / jvs / flx / ori / sen / emo / neo) to
 * clean HarmonyOS NEXT native capability slots.
 *
 * License: MIT OR Apache-2.0
 */

export type LuxLiveViewMode =
  | 'compact_controlling'
  | 'compact_approval'
  | 'expanded_controlling'
  | 'expanded_approval';

export interface LuxDiscoveredDevice {
  readonly id: string;
  readonly name: string;
  readonly endpointHint: string;
  readonly online: boolean;
}

export interface LuxShortcutBinding {
  readonly id: string;
  readonly keycap: string;
  readonly label: string;
  readonly keyCode: number;
  readonly requiresCtrlOrMeta: boolean;
}

export interface LuxMessageThread {
  readonly id: string;
  readonly sender: string;
  readonly preview: string;
  readonly timestamp: string;
  readonly unreadCount: number;
  readonly channelLabel: string;
}

export interface LuxMessageItem {
  readonly id: string;
  readonly fromSelf: boolean;
  readonly body: string;
  readonly timestamp: string;
}
