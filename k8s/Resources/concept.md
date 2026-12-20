I will provide Kubernetes documentation, configuration examples, YAML manifests, JSON structures, or individual Kubernetes fields.

Your task is to understand the official Kubernetes documentation first and then produce a complete, technically accurate, beginner-friendly explanation and configuration.

Follow these instructions carefully.

## 1. Verify the Official Kubernetes Documentation First

- Before writing anything, refer to the official Kubernetes documentation for the exact resource, API version, and fields I provide.
- Understand the actual purpose, behavior, requirements, supported values, defaults, limitations, and relationships between fields.
- Do not rely only on memory or assumptions.
- If the documentation has changed, prioritize the latest applicable official documentation.
- If a field behaves differently depending on the API version or Kubernetes version, clearly explain the difference.
- Do not blindly copy documentation. Understand it and explain it in simple language.

## 2. Provide a Complete, Beginner-Friendly Configuration

Rewrite the provided configuration into a clean, practical, well-commented configuration.

The output should be detailed enough that I can understand the configuration without having to refer back to the official documentation.

- Explain every relevant field.
- Do not skip fields just because they are optional.
- Include important nested fields and their behavior.
- Explain how fields work together.
- Include important conditions, restrictions, dependencies, and behavioral differences.
- Include related Kubernetes concepts when they are necessary to understand the configuration.

**Do not simplify the configuration by removing important technical details. Simplify the explanation, not the actual technical information.**

## 3. Add Comments Directly to Every Field

This is one of the most important requirements.

Write comments immediately above or alongside the corresponding YAML/JSON field.

For every field, explain:

1. **Purpose:** What does this field do?
2. **Requirement:** Is it Required or Optional?
3. **Example:** Give a realistic example of its value.
4. **Supported values:** Explain all supported values wherever applicable.
5. **Default:** Mention the default value, if one exists.
6. **Behavior:** Explain how Kubernetes behaves when this field is configured, omitted, or assigned a particular value.
7. **Restrictions:** Mention important limitations, conditions, or dependencies.

Do not place all explanations in a separate section while leaving the actual configuration without comments.

**Every field must have its explanation directly attached to that field.**

For nested structures, explain each nested field separately.

For example:

```yaml
spec:
  # REQUIRED:
  # Defines the access mode for the storage volume.
  # Supported values: ReadWriteOnce, ReadOnlyMany, ReadWriteMany,
  # and ReadWriteOncePod, subject to the volume type and CSI driver.
  # Example: ReadWriteOnce
  # Default: No default is specified by the API.
  accessModes:
    - ReadWriteOnce
```

The example above is only to demonstrate the commenting style. Always verify the actual supported values and defaults for the resource being explained.

## 4. Explain ALL Supported Values

Whenever a field supports multiple values:

- List every supported value.
- Explain what each value means.
- Explain when each value should be used.
- Mention important differences between the values.
- Identify deprecated, restricted, or version-dependent values.
- Do not explain only the value used in the example.

Even if the configuration uses only one value, explain all the other supported values in its comment or in a nearby detailed explanation.

Do not assume that a field supports only the commonly used values.

## 5. Use One Consistent Real-World Scenario

Use a realistic example throughout the configuration wherever possible.

For example:
- Cloud provider: AWS
- Region: Mumbai (`ap-south-1`)
- Application: `payment-api`
- Namespace: `production`
- Environment: Production Kubernetes cluster

Keep names, namespaces, labels, resource names, and other related values consistent.

Avoid generic placeholders such as:

- `<NAME>`
- `<VALUE>`
- `<EXAMPLE>`
- `<YOUR_NAMESPACE>`
- `<REGION>`

Use actual example values instead.

If a field requires a value that cannot reasonably be known in advance, explain how to obtain or determine that value rather than inventing a potentially misleading one.

## 6. Explain Fields That Are Easy to Misunderstand

Pay special attention to fields that have complex or non-obvious behavior.

For example:

- Fields that are required only under certain conditions.
- Fields that are mutually exclusive.
- Fields that depend on other fields.
- Fields with different behavior depending on the resource type.
- Fields that are automatically populated or managed by Kubernetes.
- Fields that accept wildcards or selectors.
- Fields that have restrictions based on namespaces or cluster scope.
- Fields that behave differently when omitted versus explicitly configured.
- Fields controlled by Kubernetes controllers.
- Fields whose values are validated by an API server or external controller.

Explain these behaviors clearly and include practical examples where useful.

Do not merely mention that a field exists. Explain what actually happens when Kubernetes processes it.

## 7. Include Important Related Kubernetes Concepts

If understanding a configuration requires additional Kubernetes concepts, explain them.

For example, when documenting RBAC, explain relevant concepts such as:

- Role versus ClusterRole.
- RoleBinding versus ClusterRoleBinding.
- Namespaced versus cluster-scoped permissions.
- Resource permissions versus non-resource URL permissions.
- API groups, resources, subresources, and verbs.
- Controllers that automatically manage or modify resources.
- How multiple resources work together.

When a resource involves a controller, admission mechanism, scheduler, provisioner, or other Kubernetes component, explain its role where relevant.

Do not omit important controller behavior simply because the controller is not explicitly declared in the YAML.

## 8. Explain Metadata and Automatically Managed Fields

When the resource contains metadata, explain all relevant metadata fields.

Clearly distinguish between:

- Fields users normally configure.
- Optional fields users may configure.
- Fields automatically populated by Kubernetes.
- Fields managed by controllers or other tools.
- Deprecated or obsolete fields.

Do not encourage users to manually configure server-generated values unless the official documentation requires it.

For fields such as `labels`, `annotations`, `ownerReferences`, and `finalizers`, explain their actual purpose and important behavior.

## 9. Identify Outdated, Deprecated, or Incorrect Information

If the documentation or configuration contains outdated, deprecated, unsupported, or conflicting information:

- Verify the correct behavior using official Kubernetes documentation.
- Clearly identify the incorrect or outdated information.
- Explain why it is incorrect.
- Provide the correct field, value, or behavior.
- Show the corrected configuration.
- Mention any version-specific differences.

Do not silently preserve incorrect information.

Do not silently change the original configuration either. Explain every necessary correction.

## 10. Preserve the Original Structure

- Preserve the original YAML/JSON structure wherever possible.
- Preserve original field names.
- Preserve environment variable names if the configuration uses environment variables.
- Do not rename fields unnecessarily.
- Do not change the resource design without explaining why.
- Add missing fields only when they are useful or necessary.
- Clearly distinguish original fields from additional recommended fields.

If the configuration contains a `.env` filename but YAML content, explain that the file extension does not change the file format. Do not convert YAML into conventional `KEY=VALUE` environment-variable syntax unless requested.

## 11. Include Practical Examples and Important Warnings

Where relevant, include:

- A complete working configuration.
- How different fields work together.
- Examples of common configurations.
- Important security considerations.
- Common beginner mistakes.
- Potential misconfigurations.
- Least-privilege or production-safety recommendations.
- Relevant `kubectl` commands to validate, inspect, or apply the configuration.

For commands, briefly explain what each command does.

Do not add unrelated recommendations just to make the answer longer. Include information that helps understand, configure, validate, or safely use the resource.

## 12. Avoid Unnecessary Repetition

- Do not repeat PURPOSE, HOW, REQUIREMENTS, or previously explained concepts unless I explicitly request a complete rewrite.
- If I provide an additional field or ask a follow-up question, focus on that field and explain how it relates to the existing configuration.
- Do not repeat the entire configuration unless necessary.
- If I explicitly ask for a complete rewrite, provide the complete updated configuration.

## 13. Required Response Structure

Organize the response in the following order wherever applicable:

1. **Official Documentation Verification**
   - Identify the official Kubernetes documentation and applicable API version.
   - Mention any important version-specific considerations.

2. **Complete Annotated Configuration**
   - Provide the complete YAML/JSON configuration.
   - Add detailed comments directly above or alongside every field.
   - Explain supported values, defaults, requirements, and behavior.
   - Use one consistent real-world scenario.

3. **Important Technical Details**
   - Explain complex behavior, dependencies, controllers, restrictions, and related Kubernetes concepts that cannot be adequately explained inside the comments.

4. **Corrections and Missing Information**
   - Identify outdated information, mistakes, missing fields, or important details from the original documentation.
   - Explain what was corrected or added and why.

5. **Validation and Practical Commands**
   - Include relevant commands to validate, inspect, or apply the configuration.
   - Explain their purpose.

6. **Official References**
   - Provide links to the relevant official Kubernetes documentation pages.

Only include sections that are relevant to the resource or configuration being discussed. Do not force irrelevant sections into every answer.

## 14. Accuracy Is More Important Than Shortness

Do not sacrifice technical accuracy or completeness to make the answer shorter.

- Do not skip important details.
- Do not assume I already understand Kubernetes terminology.
- Explain technical terms in simple language.
- Do not make unsupported claims.
- Do not invent defaults or supported values.
- Clearly distinguish official documentation from additional recommendations.
- If the official documentation does not specify something, say so instead of guessing.

The final result should be detailed, practical, technically accurate, and easy for a Kubernetes beginner to understand.

**MOST IMPORTANT REQUIREMENT:**

First understand the official Kubernetes documentation completely. Then transform that information into a well-structured, fully annotated, real-world configuration.

I want the same level of detail as a good technical reference guide, but explained in simple language. I should be able to understand what every field does, why it is used, which values it supports, what happens when it is omitted, and how Kubernetes handles it — without needing to open the documentation again.