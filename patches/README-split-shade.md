# Split Control Center (Controls / Notifications) - Notes

## What you asked for
> "a control center where one side is only controls and other is only notifications"

## What this build enables (stable)
- `config_use_split_notification_shade=true` (SystemUI overlay) enables Android 14's split shade.
- In split-shade mode, **Quick Settings (controls)** and **notifications** are separated into two panels (side-by-side on landscape/large screens). This gives the "controls on one side, notifications on the other" behavior.

This is the safest, upstream-supported approach and works well on tablets/foldables/landscape.

## Phone portrait (HyperOS-like) limitation
Stock A14 SystemUI only uses split shade when the layout is "large screen" (landscape/width threshold). HyperOS shows a dedicated control center on phones too, but that is a proprietary SystemUI implementation.

To approximate that on phones you have two stable-ish options:

### Option A (recommended): Use a ROM that exposes a toggle
Evolution X / some custom trees expose a "Split shade" or "Separate QS" toggle (or QS style). If present, enable it at runtime:
- Settings > Notifications / Quick Settings / Status bar (varies by build)

No source patch needed.

### Option B: Force split shade in SystemUI (source patch)
If your tree does not expose a toggle, you can force the large-screen shade in SystemUI by adjusting the split-shade policy. The exact class differs by tree, but commonly:

- `frameworks/base/packages/SystemUI/src/com/android/systemui/statusbar/policy/SplitShadeStateController.kt` (or `.java`)
- or `LargeScreenShadeInterpolator` / `SceneContainerFlag` logic

A minimal (tree-dependent) approach is to make the controller report split shade as enabled for the configuration you want. Because this varies across A14 forks, this project ships the overlay (Option A-friendly) and this note instead of a brittle patch.

**Stability note:** Forcing split shade on small portrait screens can cause cramped QS layout on some DPIs. Test on your device; if it looks cramped, keep the overlay (it will still split in landscape) and use a QS customization tile layout.

## Quick test
After flashing: rotate to landscape and pull down the shade - controls and notifications should appear as separate panels.
