# Testing

Geometry Defense is tested using [Godot Unit Test](https://github.com/bitwes/Gut), a testing framework originally
created by bitwes.

This document will serve as a very brief intro into writing unit tests for Geometry Defense and gives developers a
minimal starting point with which to write their tests.

Outside of this document developers are encouraged to use the official [GUT Documentation](https://gut.readthedocs.io/en/latest/Quick-Start.html#creating-tests) to aid in writing tests.

## Standards

At a minimum Geometry Defense scripts should have the following test coverage

- All public functions should be tested
- Private functions with critical side effects
- State machines
- Functionally important I/O operations (file writing)

## Getting started

The typical test scripts will start with the following lines.

```gdscript
extends GutTest # MUST always extend the Godot Unit Test class

const YourScriptClass := preload("res://path/to/your/script.gd")
var test_your_script_class: YourScriptClass


# This function will be called prior to each test so it's typically
# a good idea to load your class fresh before each new test.
func before_each() -> void:
    test_path = add_child_autofree(Path.new())


# Each test function MUST begin with the word 'test'
func test_your_script_class_method() -> void:
    assert_eq(true, true) # This is the actual test
```

> This template is not required, simply recommended as a starting point.
