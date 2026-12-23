## sma11 examples

To compile, simply pull out this move:

```bash
$ pushd ..
$ fpc examples/[name]/example.pp @cc.cfg -Fiexamples/[name]
$ popd
$ [name]/example
```

Or:

```bash
$ xmake b example.[name]
```

[name] is one of the folders name in this very place.

### Naming rule

The folder name ([name] above) must be named after
the corresponding unit name (without `small.` prefix).

If the example is not written yet, you may add a file named .gitkeep into the folder.
