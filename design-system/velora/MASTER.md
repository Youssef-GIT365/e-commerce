# Velora E-Commerce — Master Design System

> Generated with `ui-ux-pro-max` for Flutter (Material 3, Light & Dark Themes, EN LTR / AR RTL).

## 1. Brand Identity
- **Brand Name:** Velora (فيلورا)
- **Positioning:** Refined Modern Lifestyle & Tech E-Commerce (Quiet Luxury meets Fluid Mobile Utility)
- **Visual Direction:** Liquid Glass navigation + Warm Alabaster surfaces + Obsidian ink + Burnished Gold CTA accents
- **Anti-patterns to Avoid:** Generic Route blue (`#004182`), vibrant/playful block colors, emojis as structural icons, unstyled `CircularProgressIndicator`, hardcoded per-screen hex values.

## 2. Semantic Color Tokens

### Light Mode
| Token | Hex | Usage |
|-------|-----|-------|
| `primary` | `#1C1917` | Primary buttons, active navigation pills, strong CTAs |
| `onPrimary` | `#FFFFFF` | Text/icons on primary |
| `secondary` | `#44403C` | Secondary actions, chips |
| `accent` | `#A16207` | Gold highlight, promo badges, ratings, active highlights |
| `onAccent` | `#FFFFFF` | Text/icons on gold accent |
| `background` | `#FAFAF9` | Scaffold background (Warm Alabaster) |
| `surface` | `#FFFFFF` | Product cards, sheets, input backgrounds |
| `surfaceVariant` | `#F5F5F4` | Subtle containers, image backdrops, muted chips |
| `textPrimary` | `#0C0A09` | Headings, product titles, prices |
| `textSecondary` | `#57534E` | Descriptions, metadata (>= 4.5:1 contrast) |
| `border` | `#E7E5E4` | Card hairlines, dividers |
| `success` | `#15803D` | Delivered, in-stock, free shipping unlocked |
| `error` | `#DC2626` | Destructive actions, form errors, discount tags |
| `warning` | `#B45309` | Low stock, offline banner |

### Dark Mode
| Token | Hex | Usage |
|-------|-----|-------|
| `primary` | `#FAFAF9` | High-contrast light buttons on dark surface |
| `onPrimary` | `#0C0A09` | Text/icons on primary |
| `secondary` | `#A8A29E` | Secondary icons/labels |
| `accent` | `#D4A017` | Champagne Gold accent (enhanced contrast on dark) |
| `onAccent` | `#0C0A09` | Text/icons on gold |
| `background` | `#0C0A09` | Deep Obsidian scaffold |
| `surface` | `#171412` | Elevated cards & bottom sheets |
| `surfaceVariant` | `#24201D` | Subtle containers, inputs, image backdrops |
| `textPrimary` | `#FAFAF9` | Headings, titles, prices |
| `textSecondary` | `#A8A29E` | Descriptions, metadata (>= 4.5:1 contrast) |
| `border` | `#2E2925` | Visible hairline borders in dark mode |
| `success` | `#22C55E` | Delivered, in-stock |
| `error` | `#EF4444` | Errors, destructive actions |
| `warning` | `#F59E0B` | Offline banner, low stock |

## 3. Typography
- **Display / Editorial Headings (EN):** `Cormorant` (600, 700) — brand wordmark, hero banners, screen titles.
- **UI Body & Numbers (EN):** `Montserrat` (400, 500, 600, 700) — prices, buttons, labels, metadata.
- **Arabic (RTL):** `Cairo` (400, 500, 600, 700) — crisp geometric Arabic legibility for both headings and body.

## 4. Spacing, Radii & Motion
- **Spacing Rhythm:** 4dp / 8dp grid (`4, 8, 12, 16, 20, 24, 32, 48`).
- **Corner Radii:** Cards `16dp`, Buttons/Inputs `14dp`, Chips/Pills `999dp`, Bottom Sheets `24dp`, Floating Glass Nav `28dp`.
- **Touch Targets:** Minimum `48x48dp` Android / `44x44pt` iOS.
- **Motion:** 180–260ms `Curves.easeOutCubic`; Hero transitions on product images; Shimmer skeletons for async loads; `RepaintBoundary` around animations.
- **Icons:** Consistent 1.75px stroke vector icons (Lucide / Phosphor style); zero emojis in UI chrome.
