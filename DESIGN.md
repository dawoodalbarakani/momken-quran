---
name: Momken Quran
description: A contemporary Madinah Mushaf experience with forest green, warm parchment and calm reading surfaces.
colors:
  forest: "#176B45"
  forest-deep: "#105537"
  forest-soft: "#E2EEE6"
  parchment: "#FAF6EE"
  parchment-surface: "#FFFCF6"
  parchment-low: "#F2EDE4"
  ink: "#24201B"
  muted-ink: "#8B7B65"
  border: "#D9CBB4"
  dark-green: "#1F221E"
  dark-surface: "#2A2E29"
  dark-surface-low: "#20231F"
  dark-ink: "#ECE7DC"
  dark-muted-ink: "#B8B1A2"
  mint: "#7FD1A6"
  mint-container: "#174832"
  dark-border: "#3A4039"
typography:
  body:
    fontFamily: "Roboto"
    fontSize: "14sp"
    fontWeight: 400
  title:
    fontFamily: "Roboto"
    fontSize: "16sp"
    fontWeight: 700
rounded:
  card: "18px"
  preview: "22px"
spacing:
  compact: "8px"
  standard: "16px"
components:
  card-default:
    backgroundColor: "{colors.parchment-surface}"
    rounded: "{rounded.card}"
    padding: "16px"
---

# Design System: Momken Quran

## Overview

**Creative North Star: "The Contemporary Madinah Mushaf"**

The interface should feel like a quiet, contemporary companion to the Madinah Mushaf: reverent without ornament overload, familiar without looking dated, and restrained enough to keep the Quran page as the visual authority. The palette pairs the companion web reader's forest-green accent and warm parchment with quiet charcoal surfaces. Green carries interaction and orientation; parchment supports daylight use; warm ink maintains legibility. The Quran page remains owned by Quran Engine/QVP and must not be recolored by application chrome.

Reading is intentionally flatter than utility surfaces. The reader should recede while navigation, settings, audio and study tools may use subtle tonal separation to communicate hierarchy without introducing dashboard-like decoration.

**Key Characteristics:**
- Forest green, warm parchment and charcoal ink.
- Flat reading surfaces with thin, quiet borders.
- Gentle tonal layering for lists, sheets and utility panels.
- Material 3 interaction patterns with Arabic-first RTL layout.
- Existing QVP page rendering remains authoritative.

## Colors

A forest-green accent and warm paper palette anchor the light theme; dark mode uses warm charcoal surfaces with a light mint accent.

### Primary
- **Forest Green**: The primary action and selected-state color. Use sparingly for icons, active labels and controls.
- **Deep Forest**: Supporting emphasis for text and selected containers; avoid using it as a large decorative field.
- **Soft Forest**: A quiet container tint for selected or emphasized states.

### Neutral
- **Warm Parchment**: The application canvas and default light scaffold surface.
- **Parchment Surface**: The clean surface for cards and focused utility content.
- **Low Parchment**: A gently differentiated surface for previews and grouped content.
- **Warm Ink**: Primary light-theme text and app-bar foreground.
- **Muted Ink**: Secondary labels and supporting information.
- **Quiet Border**: Thin separators and card outlines.
- **Warm Charcoal**: Dark-theme canvas.
- **Dark Surface**: Utility cards and grouped surfaces in dark mode.
- **Dark Ink**: Primary dark-theme text.
- **Light Mint**: Dark-theme interactive accent.

**The Forest Restraint Rule.** Green is an orientation and interaction color, not a page-filling decoration. Preserve generous neutral space around it.

## Typography

**Display Font:** No separate display face is configured; use the platform Material typography.
**Body Font:** Roboto on Android through Flutter's default Material typography.

**Character:** Clear, familiar and quiet. Typography should carry hierarchy through Material roles and weight rather than decorative typefaces or manually scaled labels.

### Hierarchy
- **Display / Headline:** Material 3 display and headline roles for rare, high-level screen titles.
- **Title:** Material title roles for section headings and sheet titles; stronger weights are used for settings headings.
- **Body:** Material body roles for reading support text and explanatory copy.
- **Label:** Material label roles for compact metadata and control captions.

**The Readability Rule.** Preserve system text scaling; do not replace scalable Material text roles with fixed pixel-sized text.

## Layout

Use directional padding, alignment and navigation so Arabic RTL remains the default while supported LTR content can lay out correctly. Utility screens use a vertically scrolling content column with 16 dp horizontal rhythm and grouped sections. The reader page itself is not a dashboard canvas: its controls remain secondary to the QVP page. Keep touch controls at least 48×48 dp and provide spacing between adjacent targets. Do not assume a phone-only width for navigation panels.

## Elevation & Depth

The reader is flat by default. Its page and persistent reading chrome should rely on calm color fields and fine borders, not floating-card shadows. Lists, settings groups, dialogs and bottom sheets may use subtle tonal elevation through Material 3 surface-container roles. The implementation uses zero card elevation; depth is communicated primarily by surface color and borders.

**The Flat Reader Rule.** Do not add elevation to the reading surface to make it feel more interactive.

## Shapes

Cards use gently rounded corners (18 px) with a one-pixel outline. The settings preview uses a slightly softer, larger container (22 px). Keep corners consistent within a screen and avoid pill shapes for large content surfaces. Use directional geometry for RTL-aware alignment.

## Components

### Buttons and Controls
Use Material 3 buttons, icon buttons, switches and sliders. Selected and enabled states use semantic forest-green roles; disabled states must remain legible and visibly inactive. Interactive targets should meet the 48×48 dp minimum.

### Cards / Containers
Cards are flat at rest, with a parchment or dark surface fill, no drop shadow, and a fine outline. Content padding is component-specific; use the 16 dp standard rhythm where a card has no stronger local pattern.

### Inputs / Fields
Use Material 3 text fields and search controls with semantic surface, outline and focus roles. Keep input direction and text alignment appropriate to the active language.

### Navigation and Sheets
Use Material app bars, navigation panels and modal bottom sheets. Utility sheets may have a gentle tonal distinction from the reader canvas; they must not obscure the page's reading hierarchy longer than necessary.

### Signature Component: Mushaf Page
The Quran page is rendered by Quran Engine/QVP. Its glyphs, page composition and Quran-specific data are outside the application theme. Do not recolor, rebuild or replace the engine's page renderer as part of visual styling.

## Do's and Don'ts

### Do:
- **Do** use semantic Material 3 color roles for all new application surfaces.
- **Do** keep the reader visually quiet with flat surfaces and fine outlines.
- **Do** use tonal surface containers to distinguish lists, sheets and utility groups.
- **Do** preserve RTL through directional layout APIs.
- **Do** validate light, dark, OLED, text scaling and RTL/LTR behavior.

### Don't:
- **Don't** apply app-theme colors to Quran Engine/QVP glyphs or page artwork.
- **Don't** add heavy shadows or decorative gradients to the reader.
- **Don't** hardcode new color literals in individual widgets when a semantic theme role exists.
- **Don't** use non-directional left/right geometry for language-aware layout.
