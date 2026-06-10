"""Sample Starlark definitions used to demonstrate Stardoc rendering.

A tiny, self-contained module that gives Stardoc something real to document: a
rule, a provider and a macro. See README.md for how to render it.
"""

GreetingInfo = provider(
    doc = "Carries a rendered greeting between rules.",
    fields = {
        "loud": "Whether the greeting was upper-cased.",
        "message": "The fully rendered greeting string.",
    },
)

def _greeting_impl(ctx):
    message = "Hello, {}!".format(ctx.attr.who)
    if ctx.attr.loud:
        message = message.upper()

    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, message + "\n")

    return [
        DefaultInfo(files = depset([out])),
        GreetingInfo(message = message, loud = ctx.attr.loud),
    ]

greeting = rule(
    implementation = _greeting_impl,
    doc = """Writes a greeting to a file.

    A deliberately tiny rule whose only purpose is to give Stardoc something
    real to document: a rule, its attributes, and a provider.
    """,
    attrs = {
        "loud": attr.bool(
            doc = "If `True`, the greeting is upper-cased.",
            default = False,
        ),
        "who": attr.string(
            doc = "Name of the entity to greet.",
            default = "world",
        ),
    },
)

def greeting_suite(name, who_list, **kwargs):
    """Convenience macro that declares one `greeting` per name in `who_list`.

    Args:
        name: Base name; each target is `"{name}_{who}"`.
        who_list: List of names to greet.
        **kwargs: Passed through to each underlying `greeting` rule.
    """
    for who in who_list:
        greeting(
            name = "{}_{}".format(name, who),
            who = who,
            **kwargs
        )
