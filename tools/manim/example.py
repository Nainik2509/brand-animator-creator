"""Example concept animation: a curve, its moving tangent and a live value."""

from manim import (
    BLUE,
    DOWN,
    UP,
    YELLOW,
    Axes,
    Create,
    DecimalNumber,
    Dot,
    FadeIn,
    Scene,
    Text,
    ValueTracker,
    Write,
    always_redraw,
    config,
)

# Manim keeps the frame 8 units tall by default. Match the width to the reel.
config.frame_height = 16
config.frame_width = 9


class ConceptReel(Scene):
    def construct(self):
        title = Text("Slope, live", font_size=72).to_edge(UP, buff=2)
        axes = Axes(x_range=[-3, 3], y_range=[0, 9, 3], x_length=7, y_length=7)
        curve = axes.plot(lambda x: x**2, color=BLUE)
        x = ValueTracker(-2)

        dot = always_redraw(
            lambda: Dot(axes.c2p(x.get_value(), x.get_value() ** 2), radius=0.14, color=YELLOW)
        )
        tangent = always_redraw(
            lambda: axes.plot(
                lambda t: 2 * x.get_value() * (t - x.get_value()) + x.get_value() ** 2,
                x_range=[x.get_value() - 0.7, x.get_value() + 0.7],
                color=YELLOW,
            )
        )
        slope = always_redraw(
            lambda: DecimalNumber(2 * x.get_value(), mob_class=Text, font_size=96).next_to(
                axes, DOWN, buff=1
            )
        )

        self.play(Write(title), Create(axes), run_time=1)
        self.play(Create(curve), run_time=1)
        self.play(FadeIn(dot), FadeIn(tangent), FadeIn(slope), run_time=0.5)
        self.play(x.animate.set_value(2), run_time=3)
        self.wait(0.5)
