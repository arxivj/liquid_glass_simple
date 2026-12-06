# How it works

This page is for the curious. You don't need any of it to use the package.

## The glass

Picture a pane of glass that's flat in the middle and rounded off toward the
edge. For every pixel, the fragment shader works out which point of the
background you'd see if you looked straight down through the glass at that
spot. In the flat middle, it's simply the point underneath. Near the edge the
surface slopes, so the ray bends (Snell's law) and lands a little further in.

If the glass is too deep for the width of its edge, neighbouring rays cross
over and you get a folded, mirrored strip along the rim. The package checks
for that and quietly reduces the depth until it stops happening.

When a bar and the button beside it melt together, they are one piece of
glass with two shapes. The shader measures how deep a pixel is inside each
shape and takes the larger of the two, which is their union. Where the two
edges come close, it adds a little extra depth, most where both are equally
near. That fills the gap between them with a smooth neck instead of a sharp
crease. The amount of smoothing grows with how hard the bar is pressed, so
the two shapes join and part gradually.

## The motion

All of the motion is done with springs. Each animated value (how much the
glass has swollen, how far it's leaning, each edge of the lens) keeps
its own position and velocity and only ever gets a new target. That's
why your finger can change direction on every frame without anything
stuttering.

## Sharing the copy of the screen

Glass can only bend what it can read, so before it draws, it needs a copy of
the screen behind it. Flutter's `BackdropGroup` lets several backdrop filters
share one copy, and every piece of glass in this package joins the nearest
group by default.

The copy is taken when the first piece of glass in the group is painted.
Anything painted later isn't in it, which has two consequences worth knowing:

- Glass that sits on top of other glass has to opt out (`grouped: false`) and
  take its own copy, or it won't show the glass underneath. The lens of the
  tab bar does this while it's lifted.
- If you paint a backdrop *between* two pieces of grouped glass, the second
  one won't show it. The example's Kit page paints all of its backdrops
  first and all of its glass afterwards for exactly this reason.

## A map of the source

The source is written to be read. If you're curious, this order works well:

| File | What's in it |
| --- | --- |
| `lib/src/liquid_glass.dart` | The `LiquidGlass` widget. Not much more than its parameters. |
| `lib/src/internal/glass_surface.dart` | How a piece of glass is painted: shadow, hairline, then the shader over the background. |
| `shaders/liquid_glass.frag` | The glass itself, pixel by pixel. |
| `lib/src/internal/rim_optics.dart` | The same edge refraction in plain Dart, plus the check that keeps rays from crossing. |
| `lib/src/internal/glass_shader.dart` | Loads the shader and passes it its values. |
| `lib/src/internal/finger_response.dart` | The swell, glow, lean and wobble. |
| `lib/src/internal/lens_bar.dart` | What the tab bar and the segmented control share: touch handling, motion, layout. |
| `lib/src/internal/lens_motion.dart` | How the lens travels and sticks to your finger. |
| `lib/src/internal/glass_outline.dart` | The shape of a piece of glass, including a bar and a button melted together. |
| `lib/src/internal/glass_thumb.dart` | The thumb shared by the switch and the slider. |
| `lib/src/internal/spring_value.dart`, `frame_loop.dart` | A value on a spring, and the loop that advances it each frame. |
