<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Sample Starlark definitions used to demonstrate Stardoc rendering.

A tiny, self-contained module that gives Stardoc something real to document: a
rule, a provider and a macro. See README.md for how to render it.

<a id="greeting"></a>

## greeting

<pre>
load("@bazel_stardoc_no_cc_toolchain//sample:sample.bzl", "greeting")

greeting(<a href="#greeting-name">name</a>, <a href="#greeting-loud">loud</a>, <a href="#greeting-who">who</a>)
</pre>

Writes a greeting to a file.

A deliberately tiny rule whose only purpose is to give Stardoc something
real to document: a rule, its attributes, and a provider.

**ATTRIBUTES**


| Name  | Description | Type | Mandatory | Default |
| :------------- | :------------- | :------------- | :------------- | :------------- |
| <a id="greeting-name"></a>name |  A unique name for this target.   | <a href="https://bazel.build/concepts/labels#target-names">Name</a> | required |  |
| <a id="greeting-loud"></a>loud |  If `True`, the greeting is upper-cased.   | Boolean | optional |  `False`  |
| <a id="greeting-who"></a>who |  Name of the entity to greet.   | String | optional |  `"world"`  |


<a id="GreetingInfo"></a>

## GreetingInfo

<pre>
load("@bazel_stardoc_no_cc_toolchain//sample:sample.bzl", "GreetingInfo")

GreetingInfo(<a href="#GreetingInfo-loud">loud</a>, <a href="#GreetingInfo-message">message</a>)
</pre>

Carries a rendered greeting between rules.

**FIELDS**

| Name  | Description |
| :------------- | :------------- |
| <a id="GreetingInfo-loud"></a>loud |  Whether the greeting was upper-cased.    |
| <a id="GreetingInfo-message"></a>message |  The fully rendered greeting string.    |


<a id="greeting_suite"></a>

## greeting_suite

<pre>
load("@bazel_stardoc_no_cc_toolchain//sample:sample.bzl", "greeting_suite")

greeting_suite(<a href="#greeting_suite-name">name</a>, <a href="#greeting_suite-who_list">who_list</a>, <a href="#greeting_suite-kwargs">kwargs</a>)
</pre>

Convenience macro that declares one `greeting` per name in `who_list`.

**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="greeting_suite-name"></a>name |  Base name; each target is `"{name}_{who}"`.   |  none |
| <a id="greeting_suite-who_list"></a>who_list |  List of names to greet.   |  none |
| <a id="greeting_suite-kwargs"></a>kwargs |  Passed through to each underlying `greeting` rule.   |  none |


