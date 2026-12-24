# Security policy

## Reporting a vulnerability

Please don't report security issues in public issues, pull requests or discussions.

Report them privately through GitHub instead: on the [Security tab](https://github.com/booqable/boomerang-api-documentation/security) of this repository, choose **Report a vulnerability**. Only Booqable's maintainers can see the report.

This covers the documentation site and this repository, and vulnerabilities in the Booqable API itself that you found while using these docs.

Please include:

- what the issue is and what an attacker could do with it
- steps to reproduce it, or a proof of concept
- the page, endpoint or file involved

We'll confirm we received your report, keep you updated while we work on it, and credit you once it's fixed, unless you'd rather stay anonymous.

## Supported versions

Only the live site at developers.booqable.com and the `master` branch are supported. Fixes aren't backported.

## Testing

Only test against your own Booqable account. Don't access or change other customers' data, and don't run tests that could degrade the service for others, such as denial of service or automated scanning at high volume.
