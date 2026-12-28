#!/bin/bash

# ============================================================
# kubectl autoscale
# ============================================================
#
# PURPOSE:
#   Automatically increases or decreases the number of Pods
#   running for a Kubernetes workload based on resource usage.
#
#   kubectl autoscale creates a HorizontalPodAutoscaler (HPA).
#
#   HPA = Horizontal Pod Autoscaler.
#
#   It can automatically adjust the number of replicas based
#   on CPU or memory metrics.
#
#   SUPPORTED WORKLOAD TYPES:
#     - Deployment
#     - ReplicaSet
#     - StatefulSet
#     - ReplicationController
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --cpu=70%
#
#   Meaning:
#     Create an autoscaler for the nginx Deployment.
#
#     Minimum Pods: 2
#     Maximum Pods: 10
#     Target CPU utilization: 70%
#
#   Kubernetes will try to maintain CPU utilization around
#   the configured target by increasing or decreasing Pods.
#
#
# ============================================================
# IMPORTANT: HOW AUTOSCALING WORKS
# ============================================================
#
#   Imagine your application normally runs with 2 Pods.
#
#   During heavy traffic:
#     CPU usage increases.
#     HPA may increase the number of Pods.
#
#   During low traffic:
#     CPU usage decreases.
#     HPA may reduce the number of Pods.
#
#   Example:
#
#     Minimum replicas: 2
#     Maximum replicas: 10
#     CPU target:       70%
#
#     Low traffic:
#       2 Pods
#
#     Medium traffic:
#       4 Pods
#
#     High traffic:
#       8 Pods
#
#   These numbers are illustrative.
#   The actual replica count depends on observed metrics,
#   resource requests, and autoscaler behavior.
#
#   IMPORTANT:
#     CPU and memory utilization percentages are calculated
#     relative to the resource requests configured on Pods.
#
#     For example:
#       CPU request = 500m
#       CPU target  = 70%
#
#       Target average CPU usage = 350m per Pod.
#
#     If resource requests are missing, utilization-based
#     scaling may not work as expected.
#
#
# ============================================================
# BASIC SYNTAX
# ============================================================
#
#   kubectl autoscale ( -f FILENAME | TYPE NAME | TYPE/NAME )
#       [--min=MINPODS]
#       --max=MAXPODS
#       [--cpu=CPU]
#       [--memory=MEMORY]
#
#   You must identify the workload using one of these methods:
#
#     1. -f FILENAME
#        Use a manifest file.
#
#     2. TYPE NAME
#        Specify the resource type and name separately.
#
#     3. TYPE/NAME
#        Specify the resource type and name together.
#
#   TYPE:
#     deployment
#     replicaset
#     statefulset
#     rc
#
#   NAME:
#     Name of the workload.
#
#   --max:
#     Required maximum number of Pods.
#
#   --min:
#     Optional minimum number of Pods.
#
#
# ============================================================
# EXAMPLE 1: AUTOSCALE A DEPLOYMENT
# ============================================================
#
#   kubectl autoscale deployment foo --min=2 --max=10
#
#   Creates an autoscaler for Deployment "foo".
#
#   Minimum replicas:
#     2
#
#   Maximum replicas:
#     10
#
#   CPU target:
#     Not explicitly specified.
#
#   Kubernetes uses the default autoscaling policy behavior
#   for this command.
#
#   IMPORTANT:
#     This example does not explicitly configure a CPU or
#     memory target.
#
#
# ============================================================
# EXAMPLE 2: AUTOSCALE A REPLICATION CONTROLLER
# ============================================================
#
#   kubectl autoscale rc foo --max=5 --cpu=80%
#
#   Creates an autoscaler for ReplicationController "foo".
#
#   Maximum replicas:
#     5
#
#   Minimum replicas:
#     Not specified.
#
#   CPU target:
#     80% of requested CPU.
#
#   rc is the shortcut for replicationcontroller.
#
#
# ============================================================
# EXAMPLE 3: AUTOSCALE USING CPU AND MEMORY QUANTITIES
# ============================================================
#
#   kubectl autoscale deployment bar \
#     --min=3 \
#     --max=6 \
#     --cpu=500m \
#     --memory=200Mi
#
#   Creates an autoscaler for Deployment "bar".
#
#   Minimum replicas:
#     3
#
#   Maximum replicas:
#     6
#
#   CPU target:
#     500 milliCPU average value.
#
#   Memory target:
#     200 MiB average value.
#
#   IMPORTANT:
#     CPU and memory values without percentage signs are
#     interpreted as resource quantities, not percentages.
#
#
# ============================================================
# EXAMPLE 4: AUTOSCALE USING CPU AND MEMORY PERCENTAGES
# ============================================================
#
#   kubectl autoscale deployment bar \
#     --min=2 \
#     --max=8 \
#     --cpu=60% \
#     --memory=70%
#
#   Creates an autoscaler for Deployment "bar".
#
#   Minimum replicas:
#     2
#
#   Maximum replicas:
#     8
#
#   CPU target:
#     60% of requested CPU.
#
#   Memory target:
#     70% of requested memory.
#
#   Kubernetes uses these targets when deciding whether
#   to increase or decrease the number of Pods.
#
#
# ============================================================
# UNDERSTANDING CPU UNITS
# ============================================================
#
#   Kubernetes measures CPU in CPU cores.
#
#   Common CPU quantities:
#
#     1 CPU  = 1 full CPU core
#     500m   = 0.5 CPU core
#     250m   = 0.25 CPU core
#     100m   = 0.1 CPU core
#
#   The letter "m" means milliCPU.
#
#   Examples:
#
#     --cpu=500m
#       Target average CPU usage of 500 milliCPU.
#
#     --cpu=1
#       Target average CPU usage of 1 CPU core.
#
#     --cpu=70%
#       Target average CPU utilization of 70% of requested CPU.
#
#   IMPORTANT DIFFERENCE:
#
#     --cpu=500m
#       Specifies an average CPU quantity.
#
#     --cpu=70%
#       Specifies a percentage of requested CPU.
#
#
# ============================================================
# UNDERSTANDING MEMORY UNITS
# ============================================================
#
#   Kubernetes memory quantities commonly use binary units.
#
#   Common memory quantities:
#
#     1Ki = 1 Kibibyte
#     1Mi = 1 Mebibyte
#     1Gi = 1 Gibibyte
#
#   Examples:
#
#     --memory=200Mi
#       Target average memory usage of 200 MiB.
#
#     --memory=1Gi
#       Target average memory usage of 1 GiB.
#
#     --memory=70%
#       Target average memory utilization of 70%
#       of requested memory.
#
#   A value without units is treated as a quantity in MiB.
#
#   Example:
#
#     --memory=200
#
#   Is interpreted as:
#
#     --memory=200Mi
#
#
# ============================================================
# OPTIONS
# ============================================================
#
#
# ------------------------------------------------------------
# 1. --allow-missing-template-keys
#    Default: true
# ------------------------------------------------------------
#
#   Controls how templates handle missing fields or map keys.
#
#   If true:
#     Ignore errors caused by missing fields or map keys
#     in the template.
#
#   If false:
#     Do not ignore those missing-field or missing-key errors.
#
#   IMPORTANT:
#     This option only applies to:
#       - Go templates
#       - JSONPath output formats
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --max=10 \
#       -o go-template \
#       --allow-missing-template-keys=true
#
#   This option affects template output processing.
#   It does not affect autoscaling decisions.
#
#
# ------------------------------------------------------------
# 2. --cpu string
# ------------------------------------------------------------
#
#   Specifies the target CPU utilization or average CPU value
#   across the Pods.
#
#   Two types of values are supported:
#
#     A. Percentage
#     B. CPU quantity
#
#
#   A. PERCENTAGE
#
#     Example:
#
#       --cpu=70%
#
#     Meaning:
#       Target average CPU utilization of 70% of requested CPU.
#
#     Another example:
#
#       --cpu=50%
#
#     Meaning:
#       Target average CPU utilization of 50% of requested CPU.
#
#
#   B. CPU QUANTITY
#
#     Example:
#
#       --cpu=500m
#
#     Meaning:
#       Target average CPU usage of 500 milliCPU.
#
#     Another example:
#
#       --cpu=1
#
#     Meaning:
#       Target average CPU usage of 1 CPU core.
#
#
#   VALUE WITHOUT UNITS:
#
#     Example:
#
#       --cpu=500
#
#     Is treated as:
#
#       --cpu=500m
#
#     The default unit for a value without units is milliCPU.
#
#
#   IMPORTANT DIFFERENCE:
#
#     --cpu=70%
#       Percentage of requested CPU.
#
#     --cpu=500m
#       Average CPU quantity.
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=8 \
#       --cpu=70%
#
#
# ------------------------------------------------------------
# 3. --dry-run string
#    Default: "none"
# ------------------------------------------------------------
#
#   Controls whether the autoscaler object is actually sent
#   or persisted.
#
#   Accepted values:
#
#     none
#       Normal operation.
#       The autoscaler is created in the cluster.
#
#     client
#       Only prints the object that would be sent.
#       Does not send it to the API server.
#
#     server
#       Sends the request to the API server but does not
#       persist the resource.
#
#
#   EXAMPLE 1: NORMAL OPERATION
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --cpu=70% \
#       --dry-run=none
#
#     Creates the autoscaler normally.
#
#
#   EXAMPLE 2: CLIENT DRY-RUN
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --cpu=70% \
#       --dry-run=client
#
#     Prints the object that would be sent without sending it.
#
#
#   EXAMPLE 3: SERVER DRY-RUN
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --cpu=70% \
#       --dry-run=server
#
#     Sends a dry-run request to the API server.
#     The resource is not persisted.
#
#   WHY USE DRY-RUN?
#     Preview the autoscaler object before creating it.
#
#
# ------------------------------------------------------------
# 4. --field-manager string
#    Default: "kubectl-autoscale"
# ------------------------------------------------------------
#
#   Specifies the manager name used to track ownership
#   of fields in the Kubernetes object.
#
#   Kubernetes uses field management to track which manager
#   manages particular fields.
#
#   Default:
#
#     kubectl-autoscale
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --field-manager=my-autoscaler-manager
#
#   Meaning:
#     Use "my-autoscaler-manager" as the field manager name.
#
#   WHY USE THIS?
#     Useful when identifying which tool or process manages
#     fields on Kubernetes objects.
#
#
# ------------------------------------------------------------
# 5. -f, --filename strings
# ------------------------------------------------------------
#
#   Specifies a filename, directory, or URL containing
#   the resource to autoscale.
#
#   Short form:
#     -f
#
#   Long form:
#     --filename
#
#   EXAMPLE 1: FILE
#
#     kubectl autoscale -f deployment.yaml \
#       --min=2 \
#       --max=10 \
#       --cpu=70%
#
#   Reads the workload definition from deployment.yaml.
#
#
#   EXAMPLE 2: DIRECTORY
#
#     kubectl autoscale -f ./manifests/ \
#       --min=2 \
#       --max=10
#
#   Reads resource definitions from the directory.
#
#
#   EXAMPLE 3: URL
#
#     kubectl autoscale \
#       -f https://example.com/deployment.yaml \
#       --min=2 \
#       --max=10
#
#   Reads the resource definition from the specified URL.
#
#   IMPORTANT:
#     Use -f when you want to identify the workload
#     through a manifest rather than TYPE and NAME.
#
#
# ------------------------------------------------------------
# 6. -h, --help
# ------------------------------------------------------------
#
#   Displays help information for the autoscale command.
#
#   Example:
#
#     kubectl autoscale --help
#
#
# ------------------------------------------------------------
# 7. -k, --kustomize string
# ------------------------------------------------------------
#
#   Processes a Kustomization directory.
#
#   Kustomize allows you to organize and customize Kubernetes
#   manifests.
#
#   Example directory:
#
#     application/
#       kustomization.yaml
#       deployment.yaml
#       service.yaml
#
#   Example:
#
#     kubectl autoscale -k ./application/ \
#       --min=2 \
#       --max=10
#
#   Processes the Kustomization directory as the input source.
#
#   IMPORTANT:
#     -k cannot be used together with:
#
#       -f
#       -R
#
#     Choose one input method.
#
#
# ------------------------------------------------------------
# 8. --max int32
#    Default: -1
# ------------------------------------------------------------
#
#   Specifies the maximum number of Pods the autoscaler
#   is allowed to set.
#
#   REQUIRED:
#     You must provide a valid maximum value.
#
#   Documented default:
#     -1
#
#   -1 indicates that no valid maximum has been supplied.
#   You must specify --max when creating the autoscaler.
#
#   Example:
#
#     kubectl autoscale deployment nginx --max=10
#
#   Meaning:
#     The autoscaler cannot scale above 10 replicas.
#
#   Another example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=20
#
#   Meaning:
#     Maximum number of replicas is 20.
#
#   IMPORTANT:
#     The maximum is the upper scaling limit.
#     It does not mean Kubernetes immediately creates that
#     number of Pods.
#
#
# ------------------------------------------------------------
# 9. --memory string
# ------------------------------------------------------------
#
#   Specifies the target memory utilization or average
#   memory quantity across the Pods.
#
#   Two types of values are supported:
#
#     A. Percentage
#     B. Memory quantity
#
#
#   A. PERCENTAGE
#
#     Example:
#
#       --memory=70%
#
#     Meaning:
#       Target average memory utilization of 70% of
#       requested memory.
#
#     Another example:
#
#       --memory=60%
#
#     Meaning:
#       Target average memory utilization of 60% of
#       requested memory.
#
#
#   B. MEMORY QUANTITY
#
#     Example:
#
#       --memory=200Mi
#
#     Meaning:
#       Target average memory usage of 200 MiB.
#
#     Another example:
#
#       --memory=1Gi
#
#     Meaning:
#       Target average memory usage of 1 GiB.
#
#
#   VALUE WITHOUT UNITS:
#
#     Example:
#
#       --memory=200
#
#     Is treated as:
#
#       --memory=200Mi
#
#     The default unit for a value without units is MiB.
#
#
#   IMPORTANT DIFFERENCE:
#
#     --memory=70%
#       Percentage of requested memory.
#
#     --memory=200Mi
#       Average memory quantity.
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --memory=70%
#
#
# ------------------------------------------------------------
# 10. --min int32
#     Default: -1
# ------------------------------------------------------------
#
#   Specifies the minimum number of Pods the autoscaler
#   is allowed to maintain.
#
#   Default:
#     -1
#
#   If --min is not specified or is negative, the server
#   applies a default value.
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10
#
#   Meaning:
#     The autoscaler should not scale below 2 replicas.
#
#   Another example:
#
#     kubectl autoscale deployment nginx \
#       --min=5 \
#       --max=20
#
#   Meaning:
#     Minimum replicas: 5
#     Maximum replicas: 20
#
#   IMPORTANT:
#     The minimum is the lower scaling limit.
#     It does not mean Kubernetes immediately creates
#     that number of Pods when the command is run.
#
#
# ------------------------------------------------------------
# 11. --name string
# ------------------------------------------------------------
#
#   Specifies the name of the newly created autoscaler object.
#
#   If omitted:
#     The name of the input workload resource is used.
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --name=nginx-hpa
#
#   Creates an autoscaler named:
#
#     nginx-hpa
#
#   Without --name:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10
#
#   The autoscaler uses the input resource name:
#
#     nginx
#
#   WHY USE THIS?
#     Useful when you want the HPA object to have a different
#     name from the workload it controls.
#
#
# ------------------------------------------------------------
# 12. -o, --output string
# ------------------------------------------------------------
#
#   Specifies the output format.
#
#   Short form:
#     -o
#
#   Long form:
#     --output
#
#   Supported formats:
#
#     json
#     yaml
#     kyaml
#     name
#     go-template
#     go-template-file
#     template
#     templatefile
#     jsonpath
#     jsonpath-as-json
#     jsonpath-file
#
#   EXAMPLE 1: YAML
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       -o yaml
#
#   Displays the generated autoscaler in YAML format.
#
#
#   EXAMPLE 2: JSON
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       -o json
#
#   Displays the generated autoscaler in JSON format.
#
#
#   EXAMPLE 3: NAME
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       -o name
#
#   Displays the resource name in a compact format.
#
#
# ------------------------------------------------------------
# 13. -R, --recursive
# ------------------------------------------------------------
#
#   Processes the directory specified by -f recursively.
#
#   Short form:
#     -R
#
#   Long form:
#     --recursive
#
#   Example directory:
#
#     manifests/
#       frontend/
#         deployment.yaml
#       backend/
#         deployment.yaml
#
#   Example:
#
#     kubectl autoscale -f ./manifests/ -R \
#       --min=2 \
#       --max=10
#
#   Processes files in the directory and its subdirectories.
#
#   WHY USE THIS?
#     Useful when manifests are organized into multiple folders.
#
#   IMPORTANT:
#     -R is used with -f.
#     It cannot be combined with -k.
#
#
# ------------------------------------------------------------
# 14. --save-config
# ------------------------------------------------------------
#
#   Controls whether the configuration of the created object
#   is saved in its kubectl.kubernetes.io/last-applied-configuration
#   annotation.
#
#   If true:
#     Saves the configuration in the annotation.
#
#   If false:
#     Leaves the annotation unchanged.
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       --save-config
#
#   WHY USE THIS?
#     Useful if you plan to manage the object later using
#     kubectl apply.
#
#   IMPORTANT:
#     This option does not enable autoscaling.
#     It controls whether the configuration is saved
#     in the object's annotation.
#
#
# ------------------------------------------------------------
# 15. --show-managed-fields
# ------------------------------------------------------------
#
#   Controls whether managedFields are included when printing
#   objects in JSON or YAML format.
#
#   managedFields:
#     Kubernetes metadata that tracks field ownership.
#
#   Example:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       -o yaml \
#       --show-managed-fields
#
#   Includes managedFields in the YAML output.
#
#   IMPORTANT:
#     This affects displayed output, not scaling behavior.
#
#
# ------------------------------------------------------------
# 16. --template string
# ------------------------------------------------------------
#
#   Specifies a Go template string or the path to a template file.
#
#   Used with:
#
#     -o=go-template
#     -o=go-template-file
#
#   Example using a template string:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       -o=go-template \
#       --template='{{.metadata.name}}'
#
#   Displays the autoscaler object's name.
#
#   Example using a template file:
#
#     kubectl autoscale deployment nginx \
#       --min=2 \
#       --max=10 \
#       -o=go-template-file \
#       --template=output-template.txt
#
#   Uses the Go template stored in output-template.txt.
#
#
# ============================================================
# API VERSION BEHAVIOR
# ============================================================
#
#   kubectl autoscale attempts to use:
#
#     autoscaling/v2
#
#   first.
#
#   If an error occurs, it falls back to:
#
#     autoscaling/v1
#
#   WHY?
#
#     Kubernetes has different API versions for HorizontalPodAutoscaler.
#
#     The v2 API supports more advanced metric configurations.
#
#     The command attempts v2 first and uses v1 as a fallback
#     when the documented fallback condition occurs.
#
#   IMPORTANT:
#     The API version used does not change the basic purpose
#     of the autoscaler.
#
#
# ============================================================
# PRACTICAL WORKFLOW
# ============================================================
#
# STEP 1: Check your Deployment.
#
#   kubectl get deployments
#
# STEP 2: Check its Pod resource requests.
#
#   kubectl describe deployment nginx
#
#   Look for CPU and memory requests in the Pod template.
#
# STEP 3: Create an autoscaler.
#
#   kubectl autoscale deployment nginx \
#     --min=2 \
#     --max=10 \
#     --cpu=70%
#
# STEP 4: Check whether the HPA was created.
#
#   kubectl get hpa
#
# STEP 5: Get detailed autoscaler information.
#
#   kubectl describe hpa nginx
#
# STEP 6: Monitor autoscaling.
#
#   kubectl get hpa --watch
#
# STEP 7: Check the number of running Pods.
#
#   kubectl get pods
#
#
# ============================================================
# USEFUL COMMANDS AFTER AUTOSCALING
# ============================================================
#
#   List all HorizontalPodAutoscalers:
#
#     kubectl get hpa
#
#   Get detailed information:
#
#     kubectl describe hpa nginx
#
#   Display HPA in YAML:
#
#     kubectl get hpa nginx -o yaml
#
#   Watch HPA changes:
#
#     kubectl get hpa --watch
#
#   Check Deployment replicas:
#
#     kubectl get deployment nginx
#
#
# ============================================================
# IMPORTANT: METRICS SERVER
# ============================================================
#
#   CPU and memory autoscaling generally requires Kubernetes
#   metrics to be available through the Metrics API.
#
#   A common component providing these metrics is metrics-server.
#
#   Check whether the Metrics API is available:
#
#     kubectl top nodes
#
#     kubectl top pods
#
#   If metrics are unavailable, the HPA may not be able
#   to calculate the desired replica count.
#
#   IMPORTANT:
#     Creating an HPA does not automatically install
#     metrics-server.
#
#
# ============================================================
# QUICK COMPARISON
# ============================================================
#
#   --min=2
#     Minimum number of Pods.
#
#   --max=10
#     Maximum number of Pods.
#
#   --cpu=70%
#     Target CPU utilization as a percentage of requested CPU.
#
#   --cpu=500m
#     Target average CPU quantity.
#
#   --memory=70%
#     Target memory utilization as a percentage of requested memory.
#
#   --memory=200Mi
#     Target average memory quantity.
#
#   --name=nginx-hpa
#     Custom name for the autoscaler object.
#
#   --dry-run=client
#     Preview the object without sending it to the API server.
#
#
# ============================================================
# IMPORTANT THINGS TO REMEMBER
# ============================================================
#
#   1. kubectl autoscale creates a HorizontalPodAutoscaler.
#
#   2. It supports Deployments, ReplicaSets, StatefulSets,
#      and ReplicationControllers.
#
#   3. --max is required.
#
#   4. --min is optional. If omitted or negative, the server
#      applies a default value.
#
#   5. CPU and memory can be specified as percentages
#      or resource quantities.
#
#   6. Percentages are calculated relative to resource requests.
#
#   7. CPU quantities use milliCPU when no unit is specified.
#
#   8. Memory quantities use MiB when no unit is specified.
#
#   9. Metrics must be available for CPU/memory-based
#      autoscaling to work properly.
#
#  10. Use kubectl get hpa to inspect the autoscaler.
#
#  11. kubectl autoscale tries autoscaling/v2 first and
#      falls back to autoscaling/v1 if an error occurs.
#
#  12. Creating an HPA does not mean the Pod count changes
#      immediately. The autoscaler adjusts replicas based
#      on observed metrics and its scaling behavior.
#
# ============================================================
# END OF kubectl autoscale GUIDE
# ============================================================