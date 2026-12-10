# Generic module TCK harness

This directory contains the reusable inner harness and the module
configuration fixtures for the boring-builds POC.

The caller provides an already reachable cluster through `KUBECONFIG` and
supplies these environment variables:

- `MODULE_DEFINITION` — fresh or authored `PlatformModuleDefinition` path;
- `INSTANCE_MANIFEST` — optional test-owned module fixture;
- `RELATED_IMAGES_FILE` — canonical `relatedImages` YAML input;
- `OPERATOR_IMAGE` — the Snapshot controller image, exported as the
  controller-image source variable;
- `MODULE_NAME` and `MODULE_NAMESPACE`;
- `PLATFORM_VERSION` and optional `PLATFORM_TYPE`;
- `ARTIFACTS_DIR`; and
- the timeout variables.

`run.sh` performs the common sequence:

```text
module lint -> module deploy --wait -> module test -> module undeploy
```

The deploy and test commands are intentionally delegated to
`odh-platform-tools`, whose test command delegates the live checks to the
shared utilities TCK. The `module undeploy` call runs from an exit trap after
a successful deployment, including when the TCK fails.

Pass `--leave-deployed` when another pipeline step must run against the
installed module. In that mode the harness still runs lint, deploy, and the
core TCK, but leaves cleanup to `undeploy.sh` (normally invoked from a Tekton
`finally` task). This keeps the module present for post-core tests while also
covering core-TCK and post-core failures.

A module-specific outer pipeline remains responsible for source checkout,
image-source preparation, cluster provisioning, pull credentials, and final
cluster reclamation. Other module operators can reuse this harness by
providing their own definition, instance fixture, and related-image adapter.
The model-registry POC additionally applies `modelregistry-instance.yaml` for
its post-core shift-left test; that fixture is module-specific, not part of the
generic harness contract.

`undeploy.sh` is the cleanup-only companion for deferred cleanup. It only
needs the cluster kubeconfig and the module name; it does not need the source
checkout or module definition.

`local-pipelinerun.yaml` is a non-Konflux simulation fixture. It clones the
pushed module revision, creates an in-cluster kubeconfig from the TaskRun
service account, runs the generic TCK, applies the shift-left
`ModelRegistry` fixture, runs the pinned `model-registry-testops` image, and
cleans up both the operand and module. It omits Snapshot/HCP provisioning.
Override the `source-revision` PipelineRun parameter with the pushed commit
that contains these files; the checked-in default is only a historical POC
revision. It requires a temporary service account with the permissions needed
by platform-tools; remove that account and its bindings after the run.

Build the tools image with `Dockerfile.platform-tools` and use a digest-pinned
reference in real CI. The defaults in the example PipelineRun are temporary
POC values and are not release references.
