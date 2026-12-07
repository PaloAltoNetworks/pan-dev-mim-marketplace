#### Fixed
- Errors are no longer ignored when debug logging is off.
- The Akamai account switch key (`account_key` in the EdgeRC JSON) is used again. It had been ignored since 4.2.
- On Windows PowerShell 5.1, discovery no longer renames every application, which created duplicate application objects. It also skips an enrollment it can't read instead of stopping.
- Status waits can no longer loop forever.
- The Dual-Stack workflow now finds the right adaptable applications, and all workflows now use their **Proxy URL**.

#### Changed
- The proxy now applies only to Akamai API calls, not to Certificate Manager calls or other scripts on the server. A proxy credential can be set with **Secondary Credential**.
- Failed web requests now log the response body, for example `invalid_scope`, instead of only *(400) Bad Request*.
