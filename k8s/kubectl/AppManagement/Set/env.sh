#!/bin/bash

# =============================================================================
# KUBECTL SET ENV
# =============================================================================
#
# PURPOSE:
#   Add, update, remove, or list environment variables in Kubernetes
#   Pods and Pod templates.
#
#   Environment variables are commonly used to configure applications.
#
#   Examples:
#     DATABASE_HOST=db-service
#     LOG_LEVEL=debug
#     APP_ENV=production
#     STORAGE_DIR=/data
#
#   kubectl set env can modify environment variables in resources such as:
#
#     Pod
#     ReplicationController
#     Deployment
#     DaemonSet
#     StatefulSet
#     CronJob
#     ReplicaSet
#
# IMPORTANT:
#   For workload resources such as Deployments, DaemonSets, and StatefulSets,
#   environment variables are updated in the Pod template.
#
#   The workload controller then creates or replaces Pods as needed to
#   apply the updated template.
#
#   For an existing standalone Pod, changing its environment definition
#   is different from changing a workload template. Pod specifications
#   generally cannot be modified in place for this purpose.
#
# =============================================================================
# 1. BASIC SYNTAX
# =============================================================================
#
# Syntax:
#
#   kubectl set env RESOURCE/NAME KEY_1=VAL_1 ... KEY_N=VAL_N
#
# Explanation:
#
#   kubectl
#       Kubernetes command-line tool.
#
#   set
#       Specifies that you want to modify a resource setting.
#
#   env
#       Specifies that you want to modify environment variables.
#
#   RESOURCE/NAME
#       Identifies the Kubernetes resource.
#
#   KEY=VALUE
#       Environment variable to add or update.
#
# Example:
#
#   kubectl set env deployment/myapp APP_ENV=production
#
# Explanation:
#
#   Updates the myapp Deployment's Pod template with:
#
#     APP_ENV=production
#
#   New Pods created from the updated template receive this environment
#   variable.
#
# =============================================================================
# 2. SUPPORTED RESOURCE TYPES
# =============================================================================
#
# kubectl set env supports these resource types:
#
#   pod (po)
#       A standalone Pod.
#
#   replicationcontroller (rc)
#       A controller that maintains a specified number of Pod replicas.
#
#   deployment (deploy)
#       Manages application rollouts and ReplicaSets.
#
#   daemonset (ds)
#       Ensures that Pods run on eligible Nodes.
#
#   statefulset (sts)
#       Manages stateful applications with stable Pod identities.
#
#   cronjob (cj)
#       Creates Jobs according to a schedule.
#
#   replicaset (rs)
#       Maintains a specified number of matching Pods.
#
# Examples:
#
#   kubectl set env deployment/myapp APP_ENV=production
#
#   kubectl set env daemonset/log-agent LOG_LEVEL=info
#
#   kubectl set env statefulset/database DB_MODE=primary
#
#   kubectl set env cronjob/backup-job BACKUP_DIR=/backup
#
#   kubectl set env rc/my-controller APP_ENV=testing
#
#   kubectl set env rs/my-replicaset APP_ENV=production
#
# =============================================================================
# 3. ADD AN ENVIRONMENT VARIABLE TO A DEPLOYMENT
# =============================================================================
#
# Command:
#
#   kubectl set env deployment/registry STORAGE_DIR=/local
#
# Explanation:
#
#   Adds the environment variable:
#
#     STORAGE_DIR=/local
#
#   to the Pod template of the registry Deployment.
#
# Practical scenario:
#
#   Your application stores temporary files in a directory.
#   You want to configure that directory without manually editing YAML.
#
#   Run:
#
#     kubectl set env deployment/registry STORAGE_DIR=/local
#
#   The Deployment template is updated.
#   Kubernetes then performs the required rollout to create Pods using
#   the updated template.
#
# IMPORTANT:
#
#   Updating a Deployment's Pod template normally triggers a new rollout.
#   Existing running containers do not simply receive new environment
#   variables dynamically.
#
# =============================================================================
# 4. UPDATE AN EXISTING ENVIRONMENT VARIABLE
# =============================================================================
#
# Command:
#
#   kubectl set env deployment/myapp LOG_LEVEL=debug
#
# Explanation:
#
#   Adds LOG_LEVEL if it does not exist.
#
#   If LOG_LEVEL already exists, its value is updated by default because
#   --overwrite defaults to true.
#
# Example:
#
#   Existing:
#
#     LOG_LEVEL=info
#
#   Run:
#
#     kubectl set env deployment/myapp LOG_LEVEL=debug
#
#   Updated:
#
#     LOG_LEVEL=debug
#
# Practical scenario:
#
#   Your application is currently running with informational logging.
#   You want more detailed logs for troubleshooting.
#
#   Update the variable:
#
#     kubectl set env deployment/myapp LOG_LEVEL=debug
#
# =============================================================================
# 5. REMOVE AN ENVIRONMENT VARIABLE
# =============================================================================
#
# To remove an environment variable, append a hyphen (-) to its name.
#
# Syntax:
#
#   kubectl set env RESOURCE/NAME VARIABLE_NAME-
#
# Example:
#
#   kubectl set env deployment/myapp LOG_LEVEL-
#
# Explanation:
#
#   Removes LOG_LEVEL from the Deployment's Pod template.
#
# Another example:
#
#   kubectl set env deployment/myapp DATABASE_PASSWORD-
#
# Practical scenario:
#
#   Your application no longer uses an old environment variable.
#   Remove it from the Deployment template.
#
# IMPORTANT:
#
#   Removing an environment variable from a workload template does not
#   instantly modify the environment of an already-running process.
#   The workload must create replacement Pods for the change to take effect.
#
# =============================================================================
# 6. LIST ENVIRONMENT VARIABLES
# =============================================================================
#
# OPTION:
#
#   --list
#
# Explanation:
#
#   Displays environment variable definitions for the selected resources.
#
# Example:
#
#   kubectl set env deployment/sample-build --list
#
# Explanation:
#
#   Lists environment variables defined in the sample-build Deployment's
#   Pod template.
#
# List environment variables from all Pods:
#
#   kubectl set env pods --all --list
#
# List environment variables from all Deployments:
#
#   kubectl set env deployments --all --list
#
# List environment variables in a namespace:
#
#   kubectl set env deployments -n production --all --list
#
# IMPORTANT:
#
#   --list is a listing operation. It does not update environment variables.
#
#   This option is documented as temporary and may be removed in a future
#   kubectl version in favor of a dedicated environment-viewing command.
#
# =============================================================================
# 7. UPDATE ALL RESOURCES OF A TYPE
# =============================================================================
#
# OPTION:
#
#   --all
#
# Explanation:
#
#   Selects all resources of the specified type in the selected namespace.
#
# Example:
#
#   kubectl set env rc --all ENV=prod
#
# Explanation:
#
#   Updates all ReplicationControllers in the current namespace.
#
#   Each selected controller receives:
#
#     ENV=prod
#
# Another example:
#
#   kubectl set env deployments --all APP_ENV=production
#
# Explanation:
#
#   Updates all Deployments in the current namespace.
#
# Example using a namespace:
#
#   kubectl set env deployments --all -n production APP_ENV=production
#
# IMPORTANT:
#
#   --all does not automatically mean every namespace.
#   It selects all matching resources in the namespace being targeted.
#
#   Use the appropriate namespace option when working outside the
#   current namespace.
#
# =============================================================================
# 8. UPDATE ONLY SELECTED CONTAINERS
# =============================================================================
#
# OPTION:
#
#   -c, --containers string
#
# Default:
#
#   *
#
# Explanation:
#
#   Specifies which containers inside the selected Pod templates
#   should receive the environment variable changes.
#
#   The default wildcard (*) selects all containers.
#
# Example 1: Update all containers
#
#   kubectl set env deployment/myapp APP_ENV=production
#
# Explanation:
#
#   By default, the environment variable is applied to all containers
#   in the selected Pod template.
#
# Example 2: Update one container
#
#   kubectl set env deployment/myapp --containers=app-container APP_ENV=prod
#
# Explanation:
#
#   Updates APP_ENV only in the container named app-container.
#
# Example 3: Update multiple containers
#
#   kubectl set env deployment/myapp \
#     --containers=app-container,sidecar-container \
#     APP_ENV=production
#
# Explanation:
#
#   Selects the named containers.
#
# Example 4: Use a wildcard
#
#   kubectl set env deployment/myapp \
#     --containers='app-*' \
#     LOG_LEVEL=debug
#
# Explanation:
#
#   Container names matching the wildcard pattern are selected.
#
# Practical scenario:
#
#   Your Pod contains:
#
#     app-container
#     logging-sidecar
#
#   You want to change the application environment but leave the
#   logging sidecar unchanged.
#
#   Run:
#
#     kubectl set env deployment/myapp \
#       --containers=app-container \
#       APP_ENV=production
#
# IMPORTANT:
#
#   Container names are defined in the Pod template.
#   Check them before running the command:
#
#     kubectl get deployment myapp \
#       -o jsonpath='{.spec.template.spec.containers[*].name}'
#
# =============================================================================
# 9. IMPORT ENVIRONMENT VARIABLES FROM A SECRET
# =============================================================================
#
# OPTION:
#
#   --from
#
# Explanation:
#
#   Imports environment variables from another Kubernetes resource.
#
#   A Secret can provide sensitive configuration values such as:
#
#     DATABASE_USERNAME
#     DATABASE_PASSWORD
#     API_TOKEN
#
# Example:
#
#   kubectl set env --from=secret/mysecret deployment/myapp
#
# Explanation:
#
#   Imports keys from the Secret named mysecret and adds them as
#   environment variables to the selected containers in the Deployment.
#
# Example Secret:
#
#   apiVersion: v1
#   kind: Secret
#   metadata:
#     name: mysecret
#   type: Opaque
#   stringData:
#     DB_USER: appuser
#     DB_PASSWORD: example-password
#
# After importing, the Pod template references the Secret's values
# as environment variables.
#
# IMPORTANT:
#
#   Kubernetes Secret values are sensitive.
#   Avoid printing them in terminals, logs, YAML output, or shell history.
#
#   The example password above is illustrative only.
#
#   Secret values are not automatically refreshed inside an already-running
#   container. A Pod restart may be required after changing Secret data
#   when using environment variables.
#
# =============================================================================
# 10. IMPORT ENVIRONMENT VARIABLES FROM A CONFIGMAP
# =============================================================================
#
# Explanation:
#
#   A ConfigMap stores non-sensitive configuration data.
#
#   It can be used to provide environment variables to containers.
#
# Example ConfigMap:
#
#   apiVersion: v1
#   kind: ConfigMap
#   metadata:
#     name: myconfigmap
#   data:
#     DB_HOST: mysql-service
#     DB_PORT: "3306"
#     DB_NAME: inventory
#
# Import all ConfigMap keys:
#
#   kubectl set env --from=configmap/myconfigmap deployment/myapp
#
# Explanation:
#
#   Imports the ConfigMap entries as environment variables.
#
#   Resulting variables:
#
#     DB_HOST=mysql-service
#     DB_PORT=3306
#     DB_NAME=inventory
#
# Practical scenario:
#
#   Your application needs database connection settings.
#   Instead of manually entering each variable, import them from a ConfigMap.
#
# =============================================================================
# 11. IMPORT ONLY SPECIFIC KEYS FROM A CONFIGMAP OR SECRET
# =============================================================================
#
# OPTION:
#
#   --keys strings
#
# Explanation:
#
#   Specifies which keys should be imported from the resource named
#   with --from.
#
#   The option accepts a comma-separated list of keys.
#
# Example:
#
#   kubectl set env \
#     --keys=DB_HOST,DB_PORT \
#     --from=configmap/myconfigmap \
#     deployment/myapp
#
# Explanation:
#
#   Imports only:
#
#     DB_HOST
#     DB_PORT
#
#   Other keys in the ConfigMap are not imported by this command.
#
# Practical scenario:
#
#   A ConfigMap contains ten configuration entries, but your application
#   needs only two of them.
#
#   Use --keys to select only the required entries.
#
# Another example using a Secret:
#
#   kubectl set env \
#     --keys=DB_USER,DB_PASSWORD \
#     --from=secret/mysecret \
#     deployment/myapp
#
# IMPORTANT:
#
#   Use the exact key names that exist in the referenced resource.
#
# =============================================================================
# 12. ADD A PREFIX TO IMPORTED VARIABLE NAMES
# =============================================================================
#
# OPTION:
#
#   --prefix string
#
# Explanation:
#
#   Adds a prefix to environment variable names imported from a
#   ConfigMap or Secret.
#
# Example:
#
#   kubectl set env \
#     --from=configmap/myconfigmap \
#     --prefix=MYSQL_ \
#     deployment/myapp
#
# Suppose the ConfigMap contains:
#
#   HOST=mysql-service
#   PORT=3306
#   DATABASE=inventory
#
# With --prefix=MYSQL_, the imported environment variables become:
#
#   MYSQL_HOST=mysql-service
#   MYSQL_PORT=3306
#   MYSQL_DATABASE=inventory
#
# Practical scenario:
#
#   Your application uses several services and you want to keep
#   their environment variables grouped by prefix.
#
#   For example:
#
#     MYSQL_HOST
#     MYSQL_PORT
#     REDIS_HOST
#     REDIS_PORT
#
# =============================================================================
# 13. READ ENVIRONMENT VARIABLES FROM STANDARD INPUT
# =============================================================================
#
# SPECIAL SYNTAX:
#
#   kubectl set env --env -
#
# Explanation:
#
#   When --env - is used, kubectl reads environment variable definitions
#   from standard input (STDIN).
#
#   The input uses standard environment-variable syntax.
#
# Example:
#
#   echo "APP_ENV=production" | \
#     kubectl set env deployment/myapp --env -
#
# Explanation:
#
#   1. echo produces APP_ENV=production.
#   2. The pipe sends that text to kubectl.
#   3. kubectl reads the variable definition from standard input.
#   4. The Deployment's Pod template is updated.
#
# Another example:
#
#   cat app.env | kubectl set env deployment/myapp --env -
#
# Example app.env:
#
#   APP_ENV=production
#   LOG_LEVEL=info
#   STORAGE_DIR=/data
#
# Practical scenario:
#
#   Your environment variables are stored in a file.
#   You want to send them to kubectl without typing each variable manually.
#
# =============================================================================
# 14. IMPORT VARIABLES FROM THE LOCAL SHELL ENVIRONMENT
# =============================================================================
#
# OPTION:
#
#   -e, --env strings
#
# Explanation:
#
#   Specifies environment variable definitions to set.
#
#   It can also be used to pass environment variables read from standard
#   input when combined with the special --env - syntax.
#
# Example from the documentation:
#
#   env | grep RAILS_ | kubectl set env -e - deployment/registry
#
# Explanation:
#
#   env
#       Prints environment variables from the current local shell process.
#
#   grep RAILS_
#       Selects variables whose names contain RAILS_.
#
#   |
#       Sends the selected lines to the next command.
#
#   kubectl set env -e -
#       Reads the environment definitions from standard input.
#
#   deployment/registry
#       Updates the registry Deployment.
#
# Practical scenario:
#
#   Your local shell contains:
#
#     RAILS_ENV=production
#     RAILS_LOG_LEVEL=info
#     HOME=/home/user
#
#   The grep command selects the RAILS_ variables and sends them to kubectl.
#
# IMPORTANT:
#
#   Be careful when importing local shell variables.
#   They may contain credentials, tokens, or other sensitive information.
#
# =============================================================================
# 15. PREVENT OVERWRITING EXISTING VARIABLES
# =============================================================================
#
# OPTION:
#
#   --overwrite
#
# Default:
#
#   true
#
# Explanation:
#
#   Controls whether existing environment variables can be overwritten.
#
# Default behavior:
#
#   kubectl set env deployment/myapp LOG_LEVEL=debug
#
#   If LOG_LEVEL already exists, its value can be updated.
#
# Disable overwriting:
#
#   kubectl set env deployment/myapp \
#     --overwrite=false \
#     LOG_LEVEL=debug
#
# Explanation:
#
#   If LOG_LEVEL already exists, kubectl rejects the attempted overwrite.
#
# Practical scenario:
#
#   You are running a script that adds environment variables.
#   You do not want the script to accidentally replace existing values.
#
#   Use:
#
#     --overwrite=false
#
# IMPORTANT:
#
#   The default is true, so existing values are normally replaced when
#   you set the same variable name.
#
# =============================================================================
# 16. SELECT RESOURCES USING LABELS
# =============================================================================
#
# OPTION:
#
#   -l, --selector string
#
# Explanation:
#
#   Selects resources using their labels.
#
# Supported operators:
#
#   =       Equal to
#   ==      Equal to
#   !=      Not equal to
#   in      Value must belong to a specified set
#   notin   Value must not belong to a specified set
#
# All specified constraints must match.
#
# Example 1:
#
#   kubectl set env deployments \
#     -l app=backend \
#     APP_ENV=production
#
# Explanation:
#
#   Updates Deployments with the label:
#
#     app=backend
#
# Example 2:
#
#   kubectl set env deployments \
#     -l 'environment in (production,staging)' \
#     LOG_LEVEL=info
#
# Explanation:
#
#   Updates Deployments whose environment label is production or staging.
#
# Practical scenario:
#
#   Your namespace contains many Deployments.
#   You want to update only those belonging to the backend application.
#
#   Use a label selector instead of specifying every Deployment name.
#
# =============================================================================
# 17. UPDATE ENVIRONMENT VARIABLES USING A MANIFEST FILE
# =============================================================================
#
# OPTION:
#
#   -f, --filename strings
#
# Explanation:
#
#   Identifies resources using a file, directory, or URL containing
#   Kubernetes resource definitions.
#
# Example:
#
#   kubectl set env -f deploy.json STORAGE_DIR=/data
#
# Explanation:
#
#   Reads the Deployment definition from deploy.json and updates
#   its environment variable definition.
#
# Example using YAML:
#
#   kubectl set env -f deployment.yaml APP_ENV=production
#
# IMPORTANT:
#
#   The command can process resource definitions identified by the file.
#   Without --local, it normally communicates with the API server
#   to update the selected resource.
#
# =============================================================================
# 18. PROCESS A DIRECTORY RECURSIVELY
# =============================================================================
#
# OPTION:
#
#   -R, --recursive
#
# Explanation:
#
#   Processes files in the directory specified by -f recursively.
#
# Example:
#
#   kubectl set env -f ./k8s-manifests \
#     -R \
#     APP_ENV=production
#
# Explanation:
#
#   Processes resource files in the specified directory and its
#   subdirectories.
#
# Practical scenario:
#
#   Your Kubernetes manifests are organized into folders:
#
#     k8s-manifests/
#       backend/
#         deployment.yaml
#       frontend/
#         deployment.yaml
#       workers/
#         deployment.yaml
#
#   You want to process the resource definitions recursively.
#
# IMPORTANT:
#
#   Recursive processing is used with -f.
#   It is not the same as selecting all resources in the cluster.
#
# =============================================================================
# 19. USE KUSTOMIZE
# =============================================================================
#
# OPTION:
#
#   -k, --kustomize string
#
# Explanation:
#
#   Processes resources from a Kustomize directory.
#
# Example:
#
#   kubectl set env -k ./overlays/production APP_ENV=production
#
# Explanation:
#
#   Reads resources from the Kustomize directory and processes them.
#
# IMPORTANT:
#
#   The documentation states that -k cannot be used together with -f
#   or -R.
#
#   Kustomize is useful when your Kubernetes configuration is organized
#   into reusable bases and environment-specific overlays.
#
# =============================================================================
# 20. GENERATE YAML OUTPUT WITHOUT CHANGING THE SERVER RESOURCE
# =============================================================================
#
# OPTION:
#
#   -o, --output string
#
# Supported formats:
#
#   json
#   yaml
#   kyaml
#   name
#   go-template
#   go-template-file
#   template
#   templatefile
#   jsonpath
#   jsonpath-as-json
#   jsonpath-file
#
# Explanation:
#
#   Controls the format of the command output.
#
# Example:
#
#   kubectl set env deployment/sample-build \
#     STORAGE_DIR=/data \
#     -o yaml
#
# Explanation:
#
#   Prints the modified Deployment as YAML.
#
#   The output shows what the updated object would look like.
#
# IMPORTANT:
#
#   Specifying -o yaml by itself does not mean the operation is local
#   or that the server object remains unchanged.
#
#   To generate output without persisting the change, use --local
#   or an appropriate --dry-run mode.
#
# =============================================================================
# 21. DRY-RUN OPTIONS
# =============================================================================
#
# OPTION:
#
#   --dry-run
#
# Default:
#
#   none
#
# Accepted values:
#
#   none
#   client
#   server
#
# Explanation:
#
#   Controls whether the requested update is actually persisted.
#
# VALUE: none
#
#   Normal behavior.
#   The resource is updated through the API server.
#
# Example:
#
#   kubectl set env deployment/myapp APP_ENV=production
#
# VALUE: client
#
#   Prints the object that would be sent without sending it to the server.
#
# Example:
#
#   kubectl set env deployment/myapp \
#     APP_ENV=production \
#     --dry-run=client \
#     -o yaml
#
# Explanation:
#
#   Generates the modified object locally without updating the live resource.
#
# VALUE: server
#
#   Sends a server-side request but does not persist the resource.
#
# Example:
#
#   kubectl set env deployment/myapp \
#     APP_ENV=production \
#     --dry-run=server \
#     -o yaml
#
# Explanation:
#
#   The API server processes the dry-run request without saving the change.
#
# Practical scenario:
#
#   Before updating a production Deployment, you want to inspect the
#   resulting YAML.
#
#   Run:
#
#     kubectl set env deployment/myapp \
#       APP_ENV=production \
#       --dry-run=client \
#       -o yaml
#
# IMPORTANT:
#
#   Dry-run does not persist the requested resource change.
#
#   Server dry-run can validate server-side behavior, subject to the
#   API server and admission configuration.
#
# =============================================================================
# 22. USE LOCAL MODE
# =============================================================================
#
# OPTION:
#
#   --local
#
# Explanation:
#
#   Processes the resource locally without contacting the Kubernetes
#   API server.
#
# Example:
#
#   kubectl set env -f deployment.yaml \
#     --local \
#     APP_ENV=production \
#     -o yaml
#
# Explanation:
#
#   1. Reads deployment.yaml.
#   2. Changes the environment variable locally.
#   3. Prints the modified resource as YAML.
#   4. Does not update the live cluster resource.
#
# Practical scenario:
#
#   You have a Deployment YAML file in your local project.
#   You want to modify its environment variables and inspect the result
#   before applying it to Kubernetes.
#
#   Use --local.
#
# IMPORTANT:
#
#   Local mode does not send the change to the API server.
#
#   You can save the output to a file and review it before applying.
#
# =============================================================================
# 23. FIELD MANAGER
# =============================================================================
#
# OPTION:
#
#   --field-manager string
#
# Default:
#
#   kubectl-set
#
# Explanation:
#
#   Specifies the manager name used to track ownership of fields
#   in Kubernetes managedFields metadata.
#
# Example:
#
#   kubectl set env deployment/myapp \
#     --field-manager=my-deployment-config \
#     APP_ENV=production
#
# Explanation:
#
#   Uses my-deployment-config as the field manager name.
#
# Practical scenario:
#
#   Multiple tools or automation systems manage the same Kubernetes resource.
#   Field managers help Kubernetes track which manager owns particular fields.
#
# IMPORTANT:
#
#   The field manager is metadata about field ownership.
#   It is not an environment variable and does not change application behavior.
#
# =============================================================================
# 24. ALLOW MISSING TEMPLATE KEYS
# =============================================================================
#
# OPTION:
#
#   --allow-missing-template-keys
#
# Default:
#
#   true
#
# Explanation:
#
#   Controls whether missing fields or map keys in a template are ignored.
#
#   This option applies only to Go template and JSONPath output formats.
#
# Example:
#
#   kubectl set env deployment/myapp APP_ENV=production \
#     -o go-template \
#     --template='{{.metadata.name}}'
#
# With the default behavior:
#
#   Missing template fields or map keys can be ignored.
#
# Set to false:
#
#   kubectl set env deployment/myapp APP_ENV=production \
#     -o go-template \
#     --allow-missing-template-keys=false \
#     --template='{{.metadata.name}}'
#
# IMPORTANT:
#
#   This option does not control whether environment variables are missing.
#   It controls missing keys while rendering supported templates.
#
# =============================================================================
# 25. DISPLAY SECRET OR CONFIGMAP REFERENCES
# =============================================================================
#
# OPTION:
#
#   --resolve
#
# Explanation:
#
#   When listing environment variables, this option shows Secret or
#   ConfigMap references.
#
# Example:
#
#   kubectl set env deployment/myapp --list --resolve
#
# Explanation:
#
#   Lists environment variable definitions and shows Secret or ConfigMap
#   references where applicable.
#
# Practical scenario:
#
#   Your Deployment gets configuration from a ConfigMap and credentials
#   from a Secret.
#
#   You want to inspect where its environment variables originate.
#
#   Use:
#
#     kubectl set env deployment/myapp --list --resolve
#
# IMPORTANT:
#
#   Be careful when inspecting Secret-related information.
#   Do not expose sensitive values in shared terminals or logs.
#
# =============================================================================
# 26. OUTPUT MANAGED FIELDS
# =============================================================================
#
# OPTION:
#
#   --show-managed-fields
#
# Explanation:
#
#   Includes managedFields metadata when printing objects in JSON or YAML.
#
# Example:
#
#   kubectl set env deployment/myapp APP_ENV=production \
#     --dry-run=client \
#     -o yaml \
#     --show-managed-fields
#
# Explanation:
#
#   Includes the managedFields metadata in the printed object when available.
#
# IMPORTANT:
#
#   managedFields records field-management information.
#   It is not application configuration.
#
# =============================================================================
# 27. TEMPLATE OUTPUT
# =============================================================================
#
# OPTION:
#
#   --template string
#
# Explanation:
#
#   Specifies a template string or template file when using:
#
#     -o=go-template
#     -o=go-template-file
#
# Example:
#
#   kubectl set env deployment/myapp APP_ENV=production \
#     --dry-run=client \
#     -o=go-template \
#     --template='{{.metadata.name}}'
#
# Explanation:
#
#   Prints the resource name using a Go template.
#
# Practical scenario:
#
#   You want to extract a particular field from the generated resource
#   instead of printing the entire YAML document.
#
# IMPORTANT:
#
#   The template format uses Go text/template syntax.
#
# =============================================================================
# 28. HELP OPTION
# =============================================================================
#
# OPTION:
#
#   -h, --help
#
# Explanation:
#
#   Displays help information for kubectl set env.
#
# Example:
#
#   kubectl set env --help
#
# =============================================================================
# 29. PRACTICAL SCENARIO: CONFIGURE A DEPLOYMENT
# =============================================================================
#
# Scenario:
#
#   You have a backend application running in a Deployment.
#   It needs the following environment variables:
#
#     APP_ENV=production
#     LOG_LEVEL=info
#     DATABASE_HOST=mysql-service
#
# Step 1: Inspect the Deployment.
#
#   kubectl get deployment backend
#
# Step 2: Add environment variables.
#
#   kubectl set env deployment/backend \
#     APP_ENV=production \
#     LOG_LEVEL=info \
#     DATABASE_HOST=mysql-service
#
# Step 3: Check the updated environment definitions.
#
#   kubectl set env deployment/backend --list
#
# Step 4: Check the rollout.
#
#   kubectl rollout status deployment/backend
#
# Step 5: Inspect the Pods.
#
#   kubectl get pods -l app=backend
#
# Step 6: Inspect container environment configuration if needed.
#
#   kubectl describe deployment backend
#
# IMPORTANT:
#
#   Confirm that the Deployment selector and Pod labels match when
#   selecting its Pods.
#
# =============================================================================
# 30. PRACTICAL SCENARIO: IMPORT CONFIGURATION FROM A CONFIGMAP
# =============================================================================
#
# Scenario:
#
#   Your application needs database configuration stored in a ConfigMap.
#
# Step 1: Check the ConfigMap.
#
#   kubectl describe configmap myconfigmap
#
# Step 2: Import its environment variables.
#
#   kubectl set env \
#     --from=configmap/myconfigmap \
#     deployment/myapp
#
# Step 3: List the environment definitions.
#
#   kubectl set env deployment/myapp --list --resolve
#
# Step 4: Check the rollout.
#
#   kubectl rollout status deployment/myapp
#
# IMPORTANT:
#
#   ConfigMap changes do not automatically update environment variables
#   inside already-running containers.
#
#   If the ConfigMap is changed later, the application may need replacement
#   Pods to receive the new values.
#
# =============================================================================
# 31. PRACTICAL SCENARIO: REMOVE AN OLD VARIABLE
# =============================================================================
#
# Scenario:
#
#   Your application no longer uses the variable OLD_API_URL.
#
# Command:
#
#   kubectl set env deployment/myapp OLD_API_URL-
#
# Explanation:
#
#   Removes OLD_API_URL from the Deployment's Pod template.
#
# Verify:
#
#   kubectl set env deployment/myapp --list
#
# Check rollout:
#
#   kubectl rollout status deployment/myapp
#
# =============================================================================
# 32. PRACTICAL SCENARIO: UPDATE ONLY ONE CONTAINER
# =============================================================================
#
# Scenario:
#
#   Your Deployment has two containers:
#
#     application
#     metrics-sidecar
#
#   You want to change LOG_LEVEL only for the application container.
#
# Command:
#
#   kubectl set env deployment/myapp \
#     --containers=application \
#     LOG_LEVEL=debug
#
# Explanation:
#
#   The environment variable is changed only in the application container's
#   Pod template definition.
#
#   The metrics-sidecar container is not selected by this command.
#
# =============================================================================
# 33. IMPORTANT: ENVIRONMENT VARIABLES VS CONFIGMAP VOLUME MOUNTS
# =============================================================================
#
# Environment variables:
#
#   Containers receive values as environment variables when they start.
#
#   Example:
#
#     APP_ENV=production
#
#   Updating the Pod template normally requires replacement Pods
#   for the new value to be available to the application process.
#
# ConfigMap volume mounts:
#
#   A ConfigMap can also be mounted as files inside a container.
#
#   Updates to mounted ConfigMap data can become visible to the container
#   eventually, depending on how the volume is mounted and consumed.
#
#   A ConfigMap mounted using subPath does not receive automatic updates.
#
# IMPORTANT:
#
#   Environment variables and mounted configuration files behave differently.
#   Choose the method that matches how your application reads configuration.
#
# =============================================================================
# 34. IMPORTANT: ENVIRONMENT VARIABLES AND SECRETS
# =============================================================================
#
# Environment variables can contain sensitive values.
#
# Examples:
#
#   DATABASE_PASSWORD
#   API_TOKEN
#   ACCESS_KEY
#
# Recommended practices:
#
#   1. Store sensitive configuration in Kubernetes Secrets.
#
#   2. Avoid typing real passwords directly into shell commands.
#
#   3. Avoid printing Secret values in terminal output.
#
#   4. Restrict access to Secrets using RBAC.
#
#   5. Be aware that processes may expose environment variables through
#      debugging tools or application diagnostics.
#
# IMPORTANT:
#
#   Kubernetes Secret data is not automatically encrypted merely because
#   it is stored in a Secret object. Configure appropriate encryption
#   and access controls for your cluster.
#
# =============================================================================
# 35. IMPORTANT DIFFERENCE: SET ENV VS EDIT
# =============================================================================
#
# kubectl set env:
#
#   Updates environment variable definitions directly.
#
#   Example:
#
#     kubectl set env deployment/myapp APP_ENV=production
#
# kubectl edit:
#
#   Opens the resource definition in an editor so you can modify
#   multiple fields.
#
#   Example:
#
#     kubectl edit deployment myapp
#
# Use kubectl set env when:
#
#   You only need to add, update, remove, or list environment variables.
#
# Use kubectl edit when:
#
#   You need to modify several parts of the resource specification.
#
# =============================================================================
# 36. IMPORTANT DIFFERENCE: SET ENV VS SET IMAGE
# =============================================================================
#
# kubectl set env:
#
#   Changes environment variable definitions.
#
#   Example:
#
#     kubectl set env deployment/myapp APP_ENV=production
#
# kubectl set image:
#
#   Changes container image definitions.
#
#   Example:
#
#     kubectl set image deployment/myapp app=myapp:v2
#
# Remember:
#
#   set env   = change container environment configuration.
#
#   set image = change container image.
#
# =============================================================================
# 37. QUICK COMMAND REFERENCE
# =============================================================================
#
# Add an environment variable:
#
#   kubectl set env deployment/myapp APP_ENV=production
#
# Update an existing variable:
#
#   kubectl set env deployment/myapp LOG_LEVEL=debug
#
# Remove a variable:
#
#   kubectl set env deployment/myapp LOG_LEVEL-
#
# List environment variables:
#
#   kubectl set env deployment/myapp --list
#
# List variables from all Deployments:
#
#   kubectl set env deployments --all --list
#
# Update all Deployments in the current namespace:
#
#   kubectl set env deployments --all APP_ENV=production
#
# Update one container:
#
#   kubectl set env deployment/myapp \
#     --containers=app-container \
#     APP_ENV=production
#
# Import from a ConfigMap:
#
#   kubectl set env --from=configmap/myconfigmap deployment/myapp
#
# Import from a Secret:
#
#   kubectl set env --from=secret/mysecret deployment/myapp
#
# Import selected ConfigMap keys:
#
#   kubectl set env --keys=DB_HOST,DB_PORT \
#     --from=configmap/myconfigmap \
#     deployment/myapp
#
# Import with a prefix:
#
#   kubectl set env --from=configmap/myconfigmap \
#     --prefix=MYSQL_ \
#     deployment/myapp
#
# Read variables from standard input:
#
#   cat app.env | kubectl set env deployment/myapp --env -
#
# Prevent overwriting existing variables:
#
#   kubectl set env deployment/myapp \
#     --overwrite=false \
#     APP_ENV=production
#
# Generate YAML without persisting the change:
#
#   kubectl set env deployment/myapp APP_ENV=production \
#     --dry-run=client -o yaml
#
# Modify a local manifest:
#
#   kubectl set env -f deployment.yaml \
#     --local APP_ENV=production -o yaml
#
# Filter resources by label:
#
#   kubectl set env deployments -l app=backend APP_ENV=production
#
# Check rollout:
#
#   kubectl rollout status deployment/myapp
#
# Display help:
#
#   kubectl set env --help
#
# =============================================================================
# END OF KUBECTL SET ENV GUIDE
# =============================================================================