---
name: PashuSetu Rural Health Network
colors:
  surface: '#f8f9ff'
  surface-dim: '#d0dbed'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e6eeff'
  surface-container-high: '#dee9fc'
  surface-container-highest: '#d9e3f6'
  on-surface: '#121c2a'
  on-surface-variant: '#3f493f'
  inverse-surface: '#27313f'
  inverse-on-surface: '#eaf1ff'
  outline: '#6f7a6e'
  outline-variant: '#becabc'
  surface-tint: '#006d30'
  primary: '#00652c'
  on-primary: '#ffffff'
  primary-container: '#15803d'
  on-primary-container: '#d3ffd5'
  inverse-primary: '#79db8d'
  secondary: '#006e2d'
  on-secondary: '#ffffff'
  secondary-container: '#7cf994'
  on-secondary-container: '#007230'
  tertiary: '#004cca'
  on-tertiary: '#ffffff'
  tertiary-container: '#2865ed'
  on-tertiary-container: '#f2f2ff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#95f8a7'
  primary-fixed-dim: '#79db8d'
  on-primary-fixed: '#00210a'
  on-primary-fixed-variant: '#005323'
  secondary-fixed: '#7ffc97'
  secondary-fixed-dim: '#62df7d'
  on-secondary-fixed: '#002109'
  on-secondary-fixed-variant: '#005320'
  tertiary-fixed: '#dbe1ff'
  tertiary-fixed-dim: '#b4c5ff'
  on-tertiary-fixed: '#00174b'
  on-tertiary-fixed-variant: '#003ea8'
  background: '#f8f9ff'
  on-background: '#121c2a'
  surface-variant: '#d9e3f6'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
  display-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 34px
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 28px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 26px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-desktop: 1.5rem
  margin: 1rem
  margin-tablet: 1.5rem
  margin-desktop: 2.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
  space-2xl: 3rem
---

## Brand & Style

This design system establishes a high-trust, agrarian-clinical interface engineered for rural Indian dairy and livestock farmers, community paravets (Pashu Sakhis), and state veterinary surveillance officers. The interface blends the scientific authority of public health infrastructure with the visceral warmth and utility of modern agritech. 

The aesthetic philosophy centers on **Tactile Agritech Minimalism**:
- **Clarity over cleverness:** Elimination of visual noise, decorative micro-interactions, and high-cognitive-load layouts. Information must be legible under direct, harsh sunlight and operable with weathered hands or basic smartphones.
- **Physical reassurance:** Surfaces feature subtle tactile warmth, distinct boundaries, and explicit containment cards to emulate physical clinical triage charts and health cards.
- **Bi-lingual legibility:** Symmetrical support for Devanagari script (Hindi) and Latin characters (English) with matched optical weights and increased vertical line allowances.
- **Calm authority in crisis:** Triage states (Urgent, Alert, Monitor, Safe) must communicate unambiguous gravity without inducing panic, relying on structural color blocking and universal iconography alongside text.

## Colors

The palette grounds the product in vitality, earth, and institutional dependability, using high-contrast foreground-to-background ratios (exceeding WCAG AAA standards for critical triage markers).

### Surface & Neutral Tones
- **Base Canvas:** `#F4F6F4` (Crisp herbal neutral to reduce harsh glare in outdoor sunlight)
- **Elevated Canvas & Card Surface:** `#FFFFFF` (Pure warm white for focal reading layers)
- **Recessed Surface:** `#EAEFEA` (Used for secondary troughs, inactive tabs, and segmented controls)
- **Text Primary:** `#111827` (Deepest neutral for maximum contrast against white)
- **Text Secondary:** `#4B5563` (Descriptive helper copy and metadata)
- **Border / Divider:** `#D1D5DB` (Structural separation lines, minimum 1px to guarantee card definition)

### Primary & Action Scale
- **Primary Brand (Deep Forest):** `#15803D` (Interactive buttons, top navigation headers, confirmed status checks)
- **Primary Deep (Active/Focus):** `#166534` (Button active state, deep clinical anchor)
- **Accent Emerald:** `#16A34A` (Positive trends, confirmed vaccinations, healthy telemetry indicators)
- **Info/Clinical Blue:** `#2563EB` with surface fill `#DBEAFE` (Tele-consultations, prescription notes, veterinary dispatch info)

### Disease Surveillance & Status Matrix
Status states use double-encoding (distinct background surface + deep foreground typography and icons):
- **Healthy / Normal:** Fill `#DCFCE7`, Border `#86EFAC`, Content `#15803D`
- **Monitor / Observation:** Fill `#FEF3C7`, Border `#FDE047`, Content `#B45309`
- **Attention / Quarantined:** Fill `#FFEDD5`, Border `#FDBA74`, Content `#C2410C`
- **Urgent / Outbreak Danger:** Fill `#FEE2E2`, Border `#FCA5A5`, Content `#B91C1C`

## Typography

Plus Jakarta Sans is selected for its wide counters, friendly open geometric profiles, and superb vertical alignment when pairing Latin glyphs with regional Indic scripts (such as Noto Sans Devanagari in bilingual rendering).

### Typographic Principles
- **Base Body Floor:** Base font size never drops below 14px on any device to ensure immediate field readability by aging users or under dusty screen conditions.
- **De-jargonized Labels:** Micro-labels avoid all-caps uppercase tracking; standard sentence case is mandatory across all Indian-language contexts to avoid awkward Devanagari glyph clipping.
- **Numeric Clarity:** Tabular figures are used for animal counts, milk yield tracking, temperature recordings, and vaccination deadlines.

## Layout & Spacing

The system enforces an uncompromising vertical rhythm based on an 8px grid (with a 4px sub-grid for icons and badges).

### Touch & Layout Architecture
- **Strict Touch Target Rule:** All actionable elements—such as symptom toggles, card taps, audio record triggers, and camera buttons—adhere to a strict minimum hit box of `48px × 48px` (ideally `56px` on field-level mobile forms).
- **Responsive Fluid Container:** 
  - **Mobile (<640px):** 4-column layout, 16px screen margin, edge-to-edge functional cards with stacked full-width CTAs.
  - **Tablet (640px - 1024px):** 8-column layout, 24px margin. Dashboard cards switch to side-by-side diagnostic views.
  - **Desktop (>1024px):** 12-column layout, maximum container constraint of 1280px with 40px margins for public health administration and epidemic heat-map monitors.

## Elevation & Depth

To remain legible in harsh glare and outdoor daylight without muddying complex diagnostic charts, this design system avoids heavy, dark drop shadows. Depth is achieved via **Tonal Layering with Low-Contrast Structural Borders and Subtle Grounding Shadows**.

### Elevation Tiers
- **Flat Ground (0px):** `#F4F6F4` backdrop.
- **Base Card (Elevation 1):** Solid `#FFFFFF` fill with a crisp `1px solid #E5E7EB` border, overlaid with an ambient shadow: `0 1px 3px 0 rgba(22, 101, 52, 0.04), 0 1px 2px -1px rgba(0, 0, 0, 0.05)`. The green undertone anchors the card naturally to the canvas.
- **Interactive Hover & Active Card (Elevation 2):** `#FFFFFF` fill with `1px solid #16A34A` border, cast with: `0 4px 6px -1px rgba(21, 128, 61, 0.08), 0 2px 4px -2px rgba(0, 0, 0, 0.05)`.
- **Modals, Urgent Triage Alerts & Floating Action Drawers (Elevation 3):** Solid `#FFFFFF` with `0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.05)`.

## Shapes

The shape system employs `roundedness: 2` (base `8px` / `0.5rem`, reaching `16px` / `1rem` on container cards). This provides a friendly, welcoming, non-intimidating visual language that feels hygienic and human without looking toy-like or juvenile.

### Shape Hierarchy
- **Inputs, Buttons, Badges, & Chips:** `8px` (`0.5rem`). Gives clear interactive boundaries.
- **Health Summary, Animal Record, and Alert Cards:** `16px` (`1rem`). Softly encapsulates clinical data groupings.
- **Audio Voice-Note Triggers & Status Pills:** Full pill (`9999px`) for immediate affordance of recording and dynamic triage states.

## Components

### Buttons
- **Primary CTA:** Minimum height `52px` (mobile). Solid `#15803D` background, `#FFFFFF` text, `8px` radius. Font weight `600`. Contains high-contrast Lucide-style line icons placed before text (e.g., Stethoscope, Camera, Send).
- **Secondary CTA:** Minimum height `52px`. `#FFFFFF` background, `#15803D` border (1.5px) and text.
- **Urgent SOS Triage Button:** Full-width `#DC2626` background, `#FFFFFF` text, paired with an emergency beacon icon for instant outbreak reporting.

### Cards & Herd Triage Blocks
- Base container: `#FFFFFF` surface with `16px` padding and `16px` border-radius.
- Cards host a mandatory status header: Left-aligned animal tag (e.g., "Tag #IN-UP-2041 / गाय"), right-aligned full-pill triage badge (e.g., "Safe / स्वस्थ", "Urgent / गंभीर").
- Direct symptom tags displayed as low-saturation tonal chips beneath animal ID.

### Chips & Symptom Multi-Select
- Used extensively for quick symptom checklists (e.g., "High Fever", "Salivation", "Limping", "Loss of Appetite").
- Inactive: `#F3F4F6` surface, `#374151` text, 1px `#E5E7EB` border.
- Selected: `#DCFCE7` surface, `#15803D` bold text, 1.5px `#16A34A` border with a checked mark icon.

### Form Inputs & Camera/Voice Triage Triggers
- **Text & Numeric Inputs:** Height `52px`, `8px` radius, `#FFFFFF` surface, `1.5px` border `#D1D5DB`. Large `18px` text entry for immediate field verification.
- **Voice Note Input Component:** Dedicated large audio capture card (`64px` height) with a green mic button and waveform preview, enabling non-literate farmers to dictate symptoms in local dialects.

### Checkboxes & Radios
- Size: `24px × 24px` outer hit box padded to `48px × 48px`.
- Active state uses deep green `#15803D` with crisp white checkmark for definitive visual confirmation.

### Bilingual Header & Audio Companion
- Every card title supports an integrated speaker icon button (`40px × 40px`) that reads the status, dosage, or warning aloud in the farmer's registered native language via lightweight TTS.