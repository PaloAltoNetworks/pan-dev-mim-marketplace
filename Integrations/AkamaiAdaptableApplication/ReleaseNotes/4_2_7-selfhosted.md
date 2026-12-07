#### Fixed
- Errors are no longer ignored when debug logging is off. A failure now stops processing whether or not a debug log is configured.
- Change management acknowledgement now sends the validation result hash.
- Status waits can no longer loop forever or retry without pausing. Each wait now has its own retry limit.
- Certificate chains with LF-only line endings are no longer dropped when **Remove Root from Chain** is enabled.
- The **Proxy URL** is no longer ignored or changed. A URL with a scheme is used as-is, `http://` is added to one without, and the configured proxy is always used.
- The Akamai account switch key (`account_key` in the EdgeRC JSON) is sent with every Akamai API call again. It had been ignored since 4.2.
- Adaptable workflows now use their **Proxy URL**.
- The Dual-Stack workflow now finds the adaptable applications by the right attribute and matches the enrollment ID exactly.
- The CN is now added to the SANs when it isn't already included.
- Cleanup after a failure no longer hides the original error, and no longer tries to remove a change that has no change ID.
- Certificate Manager tokens obtained by the driver are now revoked when they are no longer needed.
- Discovery on Windows PowerShell 5.1 no longer adds the enrollment ID to every application name, which created new application objects. Only names shared by more than one certificate get the enrollment ID.
- Discovery no longer stops at an enrollment without DNS name settings. That enrollment is logged and skipped.

#### Changed
- The proxy now applies only to Akamai API calls. It is no longer set for the whole process or session, so Certificate Manager calls and other scripts on the server don't go through it. The proxy credential now applies to all Akamai calls.
- The debug log and the error now include the response body of a failed web request, for example `invalid_scope` from Certificate Manager. Previously they showed only *(400) Bad Request*.
- The OAuth access token used by the workflows is hidden in the debug log.

#### Added
- A warning is logged when the requested CN differs from the CN of the existing Akamai enrollment.
- A message is logged when a proxy is used without a proxy credential.
- The setup instructions now explain how to use an authenticated proxy: set **Secondary Credential** to a Username Credential for the proxy on the adaptable application and on each workflow.
