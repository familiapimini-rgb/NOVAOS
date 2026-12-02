# NOVAOS native Wayland migration — current status

The former Openbox/Plank/Tint2/Picom desktop is retained only as a legacy prototype. Automatic publishing of its ISO has been disabled.

The native source base is pinned at LordOS commit `fdf0818c2bcafbe84e38b420507d60ce3326d619` as a submodule in `vendor/upstream/lordos`. NOVAOS uses that MIT-licensed engine as a technical foundation while keeping a distinct brand, theme and user-facing desktop.

The first original NOVA Glass React theme is in `desktop/nova-theme`. It has its own design tokens, top bar, auto-hiding magnifying dock, launcher, control-center panel and native window frames.

The current CI gate checks the upstream pin and compiles the NOVA theme against the native SDK. This gate does not create an ISO. The system packages, branding migration, greeter, installer, firmware QA and actual live image remain separate release blockers.
