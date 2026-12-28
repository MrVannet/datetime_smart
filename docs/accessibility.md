# Accessibility

| Need | What the package does |
| --- | --- |
| Screen readers | Days are read with the full date, state, subtitle and number of events. Controls have localized labels. |
| Keyboard | Arrow keys move by day or week, Page Up and Page Down by month, Home and End within the week. Enter or Space selects. Escape closes a modal. |
| Colour | Disabled days are struck through as well as faded. Today has an outline. |
| Contrast | High contrast mode removes transparency and strengthens text and borders. |
| Large text | Layouts are tested at double text size on a 320-pixel-wide screen. |
| Reduced motion | The system setting turns animations off. |
| Right-to-left | Layout, swipes and arrow keys are mirrored. Clock faces and digits are not. |

Automated tests check text contrast in every style, tap target size, and labels.
There has been no manual audit with VoiceOver, TalkBack or other assistive
technology yet.

## Your part

- If you use `dayBuilder`, keep enough contrast on the selected colour.
- With custom colours, check contrast again. The tests cover the default tokens.
