---
name: Retail Intelligence System
colors:
  surface: '#f7f9fc'
  surface-dim: '#d8dadd'
  surface-bright: '#f7f9fc'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f7'
  surface-container: '#eceef1'
  surface-container-high: '#e6e8eb'
  surface-container-highest: '#e0e3e6'
  on-surface: '#191c1e'
  on-surface-variant: '#464555'
  inverse-surface: '#2d3133'
  inverse-on-surface: '#eff1f4'
  outline: '#777587'
  outline-variant: '#c7c4d8'
  surface-tint: '#4f44e2'
  primary: '#4d41df'
  on-primary: '#ffffff'
  primary-container: '#675df9'
  on-primary-container: '#fffbff'
  inverse-primary: '#c4c0ff'
  secondary: '#554fbd'
  on-secondary: '#ffffff'
  secondary-container: '#908bfd'
  on-secondary-container: '#25188e'
  tertiary: '#4a41e1'
  on-tertiary: '#ffffff'
  tertiary-container: '#645efb'
  on-tertiary-container: '#fffbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e3dfff'
  primary-fixed-dim: '#c4c0ff'
  on-primary-fixed: '#100069'
  on-primary-fixed-variant: '#3622ca'
  secondary-fixed: '#e3dfff'
  secondary-fixed-dim: '#c4c0ff'
  on-secondary-fixed: '#110068'
  on-secondary-fixed-variant: '#3d35a4'
  tertiary-fixed: '#e2dfff'
  tertiary-fixed-dim: '#c3c1ff'
  on-tertiary-fixed: '#0e006a'
  on-tertiary-fixed-variant: '#3223cc'
  background: '#f7f9fc'
  on-background: '#191c1e'
  surface-variant: '#e0e3e6'
typography:
  display-lg:
    fontFamily: Manrope
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Manrope
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-sm:
    fontFamily: Manrope
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  title-lg:
    fontFamily: Hanken Grotesk
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Hanken Grotesk
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Hanken Grotesk
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Hanken Grotesk
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.5px
  headline-md-mobile:
    fontFamily: Manrope
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  gutter: 16px
  margin-mobile: 16px
  margin-tablet: 24px
---

## Brand & Style

The design system is engineered for the high-velocity environment of retail management. It prioritizes operational efficiency, clarity, and reliability. The aesthetic is rooted in **Corporate / Modern** principles with a focus on Material 3 (M3) logic, ensuring a familiar yet elevated experience for staff across different technical proficiencies.

The target audience spans from high-speed cashiers to strategic admins. The emotional response is one of **confidence and control**—the UI feels robust enough to handle complex inventory data while remaining "light" enough for a mobile-first workflow. 

Visual cues for role-based access:
- **Admin:** Deep Violet accents with sophisticated data density.
- **Manager:** Indigo-shifted tones and prominent reporting widgets.
- **Cashier:** High-contrast action zones and larger touch targets for transactional speed.

## Colors

The color palette utilizes a refined violet scale to drive the "Deep Violet" identity. 

- **Primary (#6C63FF):** Used for key action buttons, active states, and primary navigation elements.
- **Secondary (#928DFF):** Used for tonal variations in role-based headers and secondary buttons.
- **Background (#F5F7FA):** A cool-toned light gray that reduces eye strain and distinguishes the background from white surface cards.
- **Surface (#FFFFFF):** Reserved for elevated cards, modals, and input fields to create a clear "object" hierarchy.

**Role-Based Tints:**
- **Admin:** Uses the Primary color at 100% opacity.
- **Manager:** Uses a mix of Primary and Secondary to create a softer, "Overseer" palette.
- **Cashier:** High-use areas leverage the Tertiary color for maximum contrast and focus.

## Typography

This design system uses a dual-sans-serif approach to balance modern character with utilitarian legibility. 

**Manrope** is used for headlines and display text. Its geometric yet slightly warm structure provides a modern, premium feel for dashboard summaries and screen titles.

**Hanken Grotesk** is used for all body text, labels, and data entries. It is a highly legible, sharp typeface that excels in data-heavy lists and inventory tables. 

For the **Cashier UI**, use `body-lg` for product names and `display-lg` for total amounts to ensure clarity under varied lighting conditions.

## Layout & Spacing

The layout follows a 4px soft-grid system. 

- **Grid:** Use a 4-column fluid grid for mobile and an 8-column grid for tablet/POS devices.
- **Touch Targets:** All interactive elements must maintain a minimum 48x48px tap area, even if the visual representation is smaller.
- **Margins:** 16px horizontal margins are standard for mobile. In the Cashier "Check-out" view, margins may be reduced to 12px to maximize space for itemized lists.
- **Spacing Logic:** Use `md (16px)` for internal card padding and `lg (24px)` to separate distinct functional sections.

## Elevation & Depth

The design system utilizes **Ambient Shadows** to create a structured sense of depth on the light gray background.

- **Level 0 (Background):** #F5F7FA. Used for the lowest layer.
- **Level 1 (Default Surface):** White background with a 1px #E2E8F0 border or a very soft shadow (0px 2px 4px rgba(0,0,0,0.05)).
- **Level 2 (Elevated Cards):** White background with a "Soft Retail Shadow": `0px 4px 12px rgba(108, 99, 255, 0.08)`. The subtle violet tint in the shadow links the elevation back to the brand.
- **Level 3 (Modals/Overlays):** Used for active inventory edits. Shadow: `0px 8px 24px rgba(0,0,0,0.12)`.

Glassmorphism is used sparingly, only for sticky bottom navigation bars on mobile to maintain context of the content scrolling underneath.

## Shapes

The shape language is friendly yet organized. 

- **Primary Buttons:** Fixed at 16px (rounded-lg) as requested, providing a modern, "squishy" feel that is easy to tap.
- **Cards:** Use `rounded-lg` (16px) for main dashboard containers and inventory items.
- **Input Fields:** Use `rounded-md` (8px) to maintain a slightly more formal, "data-entry" feel.
- **Chips/Badges:** Use "Pill" shapes for status indicators (e.g., "In Stock", "Low Inventory").

## Components

### Buttons
- **Primary:** Deep Violet background, white text, 16px corners, 56px height for mobile main actions.
- **Secondary:** Surface color with a 1.5px Primary border.
- **Ghost:** Primary color text with no background, used for "Cancel" or "Back" actions.

### Cards
- **Product Card:** Features a Level 2 elevation. Displays image, price (bold), and a quick-add "+" button in the bottom right corner.
- **Stat Card:** Level 1 elevation, featuring a Material Symbol icon in a tinted circle (15% primary color opacity).

### Form Fields
- **Modern Outline:** Based on Material 3. Uses #6C63FF for the active border and label. Inactive state uses #E2E8F0.
- **Inventory Input:** Includes prefix/suffix icons (e.g., "$" or "units") using Material Symbols.

### Lists
- **Inventory List:** Clean rows with 16px padding. Use thin #F1F5F9 dividers. Include a swipe-to-delete action for managers.

### Icons
- Use **Material Symbols (Rounded)**. Ensure a consistent weight (Optical Size 24, Weight 400).

### Role Indicators
- **Admin:** A subtle 4px top-border on the navigation bar in Primary color.
- **Cashier:** A "Safe Mode" indicator in the status bar to show the terminal is active.