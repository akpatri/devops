#!/bin/bash

################################################################################
# KUBECTL KUSTOMIZE - BEGINNER-FRIENDLY GUIDE
#
# Purpose:
#   Build Kubernetes YAML resources using a kustomization.yaml file.
#
# Important:
#   kubectl kustomize BUILDS and PRINTS Kubernetes manifests.
#   It does NOT deploy them to the cluster.
#
#   To deploy the generated manifests, use:
#       kubectl apply -k <directory>
#
#   Or build first, then pipe the output:
#       kubectl kustomize <directory> | kubectl apply -f -
################################################################################


################################################################################
# 1. WHAT IS KUSTOMIZE?
################################################################################

# Kustomize lets you customize Kubernetes YAML files without copying and
# maintaining separate YAML files for every environment.
#
# Example:
#
#   You have one base application configuration:
#
#       deployment.yaml
#       service.yaml
#       kustomization.yaml
#
#   You want different configurations for:
#
#       development
#       staging
#       production
#
# Instead of maintaining three copies of every YAML file, you can use
# Kustomize overlays to customize the base configuration.
#
# A kustomization.yaml file tells Kustomize:
#
#   - Which Kubernetes YAML files to include.
#   - Which labels and annotations to add.
#   - Which image names or tags to change.
#   - Which replicas to configure.
#   - Which patches to apply.
#   - Which generators to use.
#
# Kustomize combines these instructions and produces final Kubernetes YAML.


################################################################################
# 2. BASIC SYNTAX
################################################################################

# Syntax:
#
#   kubectl kustomize DIR [flags]
#
# DIR:
#   Path to a directory containing a kustomization.yaml file.
#
#   It can also be a Git repository URL with a path pointing to the
#   directory containing the kustomization.yaml file.
#
#   If DIR is omitted, the current directory (.) is used.


################################################################################
# 3. BASIC EXAMPLES
################################################################################

# Example 1: Build the current directory.
#
#   kubectl kustomize
#
# Equivalent to:
#
#   kubectl kustomize .
#
# Kustomize looks for a kustomization.yaml file in the current directory
# and prints the generated Kubernetes manifests.


# Example 2: Build a specific directory.
#
#   kubectl kustomize /home/config/production
#
# Useful when your production Kubernetes configuration is stored separately.


# Example 3: Build from a GitHub repository.
#
#   kubectl kustomize \
#     https://github.com/kubernetes-sigs/kustomize.git/examples/helloWorld?ref=v1.0.6
#
# This downloads/builds the specified Kustomize configuration from the
# repository reference.
#
# ref=v1.0.6 specifies the Git reference (such as a tag or branch).
#
# For production deployments, prefer a fixed tag or commit rather than
# an unpinned branch that may change.


################################################################################
# 4. UNDERSTANDING A KUSTOMIZATION DIRECTORY
################################################################################

# Example directory structure:
#
#   my-app/
#   |
#   |-- deployment.yaml
#   |-- service.yaml
#   |
#   |-- kustomization.yaml
#
#
# Example deployment.yaml:
#
#   apiVersion: apps/v1
#   kind: Deployment
#   metadata:
#     name: nginx
#   spec:
#     replicas: 1
#     selector:
#       matchLabels:
#         app: nginx
#     template:
#       metadata:
#         labels:
#           app: nginx
#       spec:
#         containers:
#         - name: nginx
#           image: nginx:1.25
#
#
# Example service.yaml:
#
#   apiVersion: v1
#   kind: Service
#   metadata:
#     name: nginx
#   spec:
#     selector:
#       app: nginx
#     ports:
#     - port: 80
#       targetPort: 80
#
#
# Example kustomization.yaml:
#
#   apiVersion: kustomize.config.k8s.io/v1beta1
#   kind: Kustomization
#   resources:
#   - deployment.yaml
#   - service.yaml
#
#
# Build these files:
#
#   kubectl kustomize my-app/
#
# Kustomize reads the kustomization.yaml file, includes the Deployment and
# Service, and prints the combined YAML output.


################################################################################
# 5. BUILD OUTPUT VS DEPLOYMENT
################################################################################

# IMPORTANT DIFFERENCE:
#
# kubectl kustomize:
#   Builds manifests and prints them.
#   Does not create or update Kubernetes resources.
#
# kubectl apply -k:
#   Builds the Kustomize configuration and applies it to the cluster.
#
# Example: Build only.
#
#   kubectl kustomize ./my-app
#
# Example: Deploy directly.
#
#   kubectl apply -k ./my-app
#
# Example: Build and inspect before deploying.
#
#   kubectl kustomize ./my-app
#
#   kubectl apply -k ./my-app
#
# Example: Save generated YAML to a file.
#
#   kubectl kustomize ./my-app > generated.yaml
#
# Then deploy the generated file:
#
#   kubectl apply -f generated.yaml
#
# Example: Pipe generated YAML directly into kubectl apply.
#
#   kubectl kustomize ./my-app | kubectl apply -f -
#
# The dash (-) tells kubectl apply to read YAML from standard input.


################################################################################
# 6. PRACTICAL SCENARIO: DEVELOPMENT AND PRODUCTION
################################################################################

# Suppose your application needs:
#
#   Development:
#       1 replica
#       nginx:1.25
#
#   Production:
#       5 replicas
#       nginx:1.26
#
# A common Kustomize structure:
#
#   my-app/
#   |
#   |-- base/
#   |   |-- deployment.yaml
#   |   |-- service.yaml
#   |   |-- kustomization.yaml
#   |
#   |-- overlays/
#       |
#       |-- development/
#       |   |-- kustomization.yaml
#       |
#       |-- production/
#           |-- kustomization.yaml
#
# Build the development configuration:
#
#   kubectl kustomize my-app/overlays/development
#
# Build the production configuration:
#
#   kubectl kustomize my-app/overlays/production
#
# Deploy development:
#
#   kubectl apply -k my-app/overlays/development
#
# Deploy production:
#
#   kubectl apply -k my-app/overlays/production
#
# The base contains shared configuration.
# Each overlay customizes the base for a particular environment.


################################################################################
# 7. OPTIONS AND FLAGS
################################################################################


#------------------------------------------------------------------------------
# --as-current-user
#------------------------------------------------------------------------------

# Description:
#   Use the UID and GID of the command executor to run the function in
#   the container.
#
# This option relates to Kustomize functions that execute in containers.
#
# UID:
#   User ID.
#
# GID:
#   Group ID.
#
# Why is this useful?
#
#   A function may need to access mounted files or directories.
#   Running it with the current user's UID and GID can help avoid
#   file-permission problems.
#
# Example:
#
#   kubectl kustomize ./my-app --as-current-user
#
# Important:
#   This is relevant to container-based Kustomize functions.
#   It is not a general Kubernetes workload user setting.


#------------------------------------------------------------------------------
# --enable-alpha-plugins
#------------------------------------------------------------------------------

# Description:
#   Enables Kustomize plugins.
#
# Plugins can extend Kustomize with custom functionality.
#
# Example:
#
#   kubectl kustomize ./my-app --enable-alpha-plugins
#
# When might you use it?
#
#   Your kustomization uses a custom Kustomize plugin that performs
#   additional resource generation or transformation.
#
# Important:
#   Plugins can execute custom code.
#   Only enable plugins when you trust the plugin and its source.
#
#   This is an alpha-related feature and may have compatibility or
#   security implications.


#------------------------------------------------------------------------------
# --enable-helm
#------------------------------------------------------------------------------

# Description:
#   Enables the Helm chart inflator generator.
#
# Helm charts are packages used to deploy Kubernetes applications.
#
# Kustomize can use Helm charts as part of a Kustomize build when this
# option is enabled.
#
# Example:
#
#   kubectl kustomize ./my-app --enable-helm
#
# Example kustomization.yaml:
#
#   apiVersion: kustomize.config.k8s.io/v1beta1
#   kind: Kustomization
#   helmCharts:
#   - name: nginx
#     repo: https://charts.example.com
#     version: 1.0.0
#     releaseName: my-nginx
#     namespace: production
#
# The exact chart settings depend on the Helm chart and Kustomize version.
#
# Important:
#   This flag enables Helm chart processing.
#   It does not install Helm releases into your Kubernetes cluster.
#   It renders chart resources as part of the Kustomize build.


#------------------------------------------------------------------------------
# -e, --env strings
#------------------------------------------------------------------------------

# Description:
#   Specifies environment variables to be used by Kustomize functions.
#
# This option passes environment variables to functions that support
# receiving them.
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --env ENVIRONMENT=production
#
# Multiple variables can be supplied:
#
#   kubectl kustomize ./my-app \
#     --env ENVIRONMENT=production \
#     --env REGION=asia-south1
#
# Example use:
#
#   A Kustomize function may use ENVIRONMENT to decide which configuration
#   to generate.
#
# Important:
#   These are variables for Kustomize functions.
#   They are not automatically added to your application's container
#   environment variables.
#
#   To configure container environment variables, use Kubernetes
#   Deployment configuration or commands such as:
#
#       kubectl set env deployment/my-app KEY=VALUE


#------------------------------------------------------------------------------
# --helm-api-versions strings
#------------------------------------------------------------------------------

# Description:
#   Specifies Kubernetes API versions that Helm should consider available
#   through its Capabilities.APIVersions value.
#
# Helm charts can check which Kubernetes API versions are available
# before generating resources.
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-api-versions networking.k8s.io/v1
#
# Multiple API versions:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-api-versions networking.k8s.io/v1 \
#     --helm-api-versions policy/v1
#
# Why is this useful?
#
#   A Helm chart may conditionally generate resources depending on
#   whether an API version is available.
#
# Important:
#   These values are supplied to Helm during rendering.
#   They do not install or enable API versions on your Kubernetes cluster.


#------------------------------------------------------------------------------
# --helm-command string
# Default: "helm"
#------------------------------------------------------------------------------

# Description:
#   Specifies the Helm executable path or command used by the Helm
#   chart inflator generator.
#
# Default:
#
#   helm
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-command helm
#
# Example with a custom executable path:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-command /usr/local/bin/helm
#
# When might you use it?
#
#   Helm is installed in a non-standard location.
#   You want Kustomize to use a specific Helm executable.
#
# Important:
#   The specified executable must be available and usable in the
#   environment where kubectl runs.


#------------------------------------------------------------------------------
# --helm-debug
#------------------------------------------------------------------------------

# Description:
#   Enables debug output from the Helm chart inflator generator.
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-debug
#
# Useful when:
#
#   - Helm chart rendering fails.
#   - You need more information about the chart generation process.
#   - You are troubleshooting Helm integration with Kustomize.
#
# Important:
#   Debug output is for troubleshooting.
#   It does not change the purpose of the generated Kubernetes resources.


#------------------------------------------------------------------------------
# --helm-kube-version string
#------------------------------------------------------------------------------

# Description:
#   Specifies the Kubernetes version Helm should use when evaluating
#   Capabilities.KubeVersion.
#
# Helm charts can check the Kubernetes version and generate different
# resources depending on that version.
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-kube-version 1.30.0
#
# Why is this useful?
#
#   You may be rendering manifests for a cluster running a particular
#   Kubernetes version.
#
# Important:
#   This changes the version information supplied to Helm during rendering.
#   It does not upgrade or change the actual Kubernetes cluster version.


#------------------------------------------------------------------------------
# -h, --help
#------------------------------------------------------------------------------

# Description:
#   Displays help information for kubectl kustomize.
#
# Example:
#
#   kubectl kustomize --help
#
# Useful when:
#
#   You need to check available flags and their descriptions.


#------------------------------------------------------------------------------
# --load-restrictor string
# Default: "LoadRestrictionsRootOnly"
#------------------------------------------------------------------------------

# Description:
#   Controls which files a Kustomize configuration is allowed to load
#   from the local filesystem.
#
# Default:
#
#   LoadRestrictionsRootOnly
#
# This restricts local file loading to the permitted root of the
# Kustomization.
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --load-restrictor LoadRestrictionsRootOnly
#
#
# Another possible value:
#
#   LoadRestrictionsNone
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --load-restrictor LoadRestrictionsNone
#
# What does LoadRestrictionsNone do?
#
#   It allows local Kustomize configurations to load files from outside
#   their root directory.
#
# Example directory:
#
#   project/
#   |
#   |-- shared/
#   |   |-- common-config.yaml
#   |
#   |-- production/
#       |-- kustomization.yaml
#
# If production needs to reference a file outside its own root,
# LoadRestrictionsNone may allow it.
#
# Important security and portability warning:
#
#   - It weakens the normal filesystem loading restriction.
#   - It can allow access to files outside the Kustomization directory.
#   - The configuration may stop working when moved to another machine.
#   - It reduces relocatability and reproducibility.
#
# Prefer the default LoadRestrictionsRootOnly whenever possible.


#------------------------------------------------------------------------------
# --mount strings
#------------------------------------------------------------------------------

# Description:
#   Specifies storage options read from the filesystem for Kustomize
#   functions.
#
# This is related to functions that run in containers and need access
# to files or directories.
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --mount type=bind,src=/home/user/config,dst=/config
#
# The exact mount syntax depends on the function execution implementation
# and supported storage options.
#
# Why is this useful?
#
#   A function may need access to configuration files stored on the host.
#
# Important:
#   Mounting host files into a function container can expose sensitive data.
#   Only mount directories that the function actually needs.
#
#   Do not assume every Kustomize function supports every mount option.


#------------------------------------------------------------------------------
# --network
#------------------------------------------------------------------------------

# Description:
#   Enables network access for functions that declare that they need it.
#
# Example:
#
#   kubectl kustomize ./my-app --network
#
# When might you use it?
#
#   A Kustomize function needs network access to retrieve information
#   or communicate with an external service.
#
# Important:
#   This is for Kustomize functions.
#   It does not configure networking for Pods or Services in your cluster.
#
#   Network access can increase security risk because a function may
#   communicate with external systems.


#------------------------------------------------------------------------------
# --network-name string
# Default: "bridge"
#------------------------------------------------------------------------------

# Description:
#   Specifies the Docker network used to run a container-based function.
#
# Default:
#
#   bridge
#
# Example:
#
#   kubectl kustomize ./my-app \
#     --network \
#     --network-name bridge
#
# You may specify another available Docker network:
#
#   kubectl kustomize ./my-app \
#     --network \
#     --network-name my-custom-network
#
# When might you use it?
#
#   Your function container needs to use a particular Docker network.
#
# Important:
#   This option is relevant to container-based function execution.
#   The named network must exist and be usable by the container runtime.
#
#   It does not create a Kubernetes NetworkPolicy or Kubernetes network.


#------------------------------------------------------------------------------
# -o, --output string
#------------------------------------------------------------------------------

# Description:
#   Writes the generated output to the specified file path.
#
# Example:
#
#   kubectl kustomize ./my-app --output generated.yaml
#
# Short form:
#
#   kubectl kustomize ./my-app -o generated.yaml
#
# Instead of printing all generated YAML to the terminal, Kustomize
# writes it to the specified output file.
#
# Useful when:
#
#   - You want to inspect generated manifests later.
#   - You want to store the final YAML in an artifact.
#   - You want to run validation or review tools against the output.
#
# Example workflow:
#
#   kubectl kustomize ./my-app -o generated.yaml
#
#   kubectl diff -f generated.yaml
#
#   kubectl apply -f generated.yaml
#
# Important:
#   This builds and saves the manifests.
#   It does not apply them to the cluster.


################################################################################
# 8. PRACTICAL WORKFLOWS
################################################################################

#------------------------------------------------------------------------------
# Workflow 1: Build and inspect manifests
#------------------------------------------------------------------------------

#   kubectl kustomize ./overlays/production
#
# Review the generated YAML before deployment.


#------------------------------------------------------------------------------
# Workflow 2: Save production manifests
#------------------------------------------------------------------------------

#   kubectl kustomize ./overlays/production \
#     --output production.yaml
#
# View the generated file:
#
#   cat production.yaml


#------------------------------------------------------------------------------
# Workflow 3: Compare generated manifests with the cluster
#------------------------------------------------------------------------------

#   kubectl kustomize ./overlays/production \
#     --output production.yaml
#
#   kubectl diff -f production.yaml
#
# This shows the differences between the generated configuration and
# the live Kubernetes resources.
#
# Note:
#   kubectl diff can contact the API server and requires suitable access.


#------------------------------------------------------------------------------
# Workflow 4: Apply generated configuration
#------------------------------------------------------------------------------

#   kubectl apply -k ./overlays/production
#
# This is usually the simplest way to deploy a Kustomize directory.


#------------------------------------------------------------------------------
# Workflow 5: Build and apply through a pipeline
#------------------------------------------------------------------------------

#   kubectl kustomize ./overlays/production | kubectl apply -f -
#
# This builds the YAML and sends it directly to kubectl apply.
#
# Useful when you do not need to save an intermediate YAML file.


################################################################################
# 9. KUBECTL KUSTOMIZE VS KUBECTL APPLY -K
################################################################################

# kubectl kustomize:
#
#   Builds the Kustomize configuration.
#   Prints or saves generated YAML.
#   Does not deploy resources.
#
# Example:
#
#   kubectl kustomize ./production
#
#
# kubectl apply -k:
#
#   Builds the Kustomize configuration and applies the resources.
#
# Example:
#
#   kubectl apply -k ./production
#
#
# kubectl apply -f:
#
#   Applies ordinary Kubernetes YAML files.
#
# Example:
#
#   kubectl apply -f deployment.yaml
#
#
# Quick memory trick:
#
#   kustomize       = Build YAML.
#   apply -k        = Build and deploy Kustomize configuration.
#   apply -f        = Apply YAML files.


################################################################################
# 10. KUSTOMIZE VS HELM
################################################################################

# Kustomize:
#
#   - Customizes Kubernetes YAML.
#   - Uses base and overlay configurations.
#   - Does not require Helm charts.
#   - Commonly useful for environment-specific YAML changes.
#
# Helm:
#
#   - Uses charts and templates.
#   - Supports values files and release management.
#   - Can install, upgrade, and uninstall releases.
#
# Important:
#
#   kubectl kustomize --enable-helm uses Helm to render charts as part
#   of a Kustomize build.
#
#   It does not turn the build into a Helm release installation.


################################################################################
# 11. TROUBLESHOOTING
################################################################################

# Problem 1:
#
#   Error: no kustomization file found
#
# Possible cause:
#   The directory does not contain a recognized Kustomize file.
#
# Check:
#
#   ls -la ./my-app
#
# Look for:
#
#   kustomization.yaml
#   kustomization.yml
#   Kustomization
#
# Run:
#
#   kubectl kustomize ./my-app


# Problem 2:
#
#   Error: resource file not found
#
# Possible cause:
#   A resource listed in kustomization.yaml does not exist at the
#   referenced path.
#
# Check:
#
#   cat ./my-app/kustomization.yaml
#
#   ls -la ./my-app
#
# Verify every file path listed under resources.


# Problem 3:
#
#   Error: loading files outside the root
#
# Possible cause:
#   A Kustomize configuration references a local file outside its
#   permitted root directory.
#
# Preferred solution:
#   Move the shared file into an appropriate Kustomize directory
#   or restructure the base and overlay configuration.
#
# Alternative, when appropriate and trusted:
#
#   kubectl kustomize ./my-app \
#     --load-restrictor LoadRestrictionsNone
#
# Be aware of the security and portability implications.


# Problem 4:
#
#   Helm chart rendering fails
#
# Check whether Helm integration is enabled:
#
#   kubectl kustomize ./my-app --enable-helm
#
# Check Helm is installed:
#
#   helm version
#
# Enable debug output:
#
#   kubectl kustomize ./my-app \
#     --enable-helm \
#     --helm-debug
#
# If Helm is installed in a custom location, check --helm-command.


################################################################################
# 12. RELATED KUBECTL COMMANDS
################################################################################

# Build Kustomize configuration:
#
#   kubectl kustomize ./my-app
#
# Apply Kustomize configuration:
#
#   kubectl apply -k ./my-app
#
# Preview differences:
#
#   kubectl diff -k ./my-app
#
# Apply ordinary YAML:
#
#   kubectl apply -f generated.yaml
#
# Inspect resources:
#
#   kubectl get deployments
#
# Inspect a Deployment:
#
#   kubectl describe deployment nginx
#
# Check Pods:
#
#   kubectl get pods -o wide
#
# View Kustomize help:
#
#   kubectl kustomize --help


################################################################################
# 13. IMPORTANT THINGS TO REMEMBER
################################################################################

# 1. kubectl kustomize builds Kubernetes manifests.
#
# 2. If DIR is omitted, the current directory is used.
#
# 3. The directory must contain a Kustomize configuration file.
#
# 4. A Git repository URL can be used as the build source.
#
# 5. --output saves generated YAML to a file.
#
# 6. --enable-helm enables Helm chart rendering during the build.
#
# 7. --helm-kube-version and --helm-api-versions provide capability
#    information to Helm; they do not change the actual cluster.
#
# 8. --enable-alpha-plugins enables Kustomize plugins.
#
# 9. --load-restrictor controls local file loading restrictions.
#
# 10. --network and --mount relate to Kustomize function execution,
#     not Kubernetes Pod networking or storage.
#
# 11. kubectl kustomize does not deploy resources.
#
# 12. Use kubectl apply -k when you want to build and deploy a
#     Kustomize configuration.
#
# 13. Review generated manifests before applying them, especially
#     when they contain production settings or sensitive configuration.


################################################################################
# END OF KUBECTL KUSTOMIZE GUIDE
################################################################################