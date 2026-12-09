# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
For build level release notes see [https://github.com/mtconnect/cppagent/](https://github.com/eclipse-mosquitto/mosquitto)

---
## Types of changes
### `Added` for new features.
### `Changed` for changes in existing functionality.
### `Deprecated` for soon-to-be removed features.
### `Removed` for now removed features.
### `Fixed` for any bug fixes.
### `Security` in case of vulnerabilities.
---

## [Unreleased] 

## [2.1.4] 2026/12/09 - Max Harris
### Changed
- Base image is `eclipse-mosquitto:2.1.4-alpine`, the first HEMSaw image with a 2.1 broker (2.1.2 was built on the 2.0 series). Upstream publishes 2.1.x only as `-alpine`, which uses the same Alpine base as the `2.0-openssl` image and is built with OpenSSL 3. The 2.0 line continues on the `release/2.0` branch (2.0.23).
- Docker Hub `mosquitto:2.1` and `latest` move only when the release is the highest in that minor or overall (`.github/scripts/release_tags.sh`, the same rule as the adapter). Before, every tag matching `*.*.*` moved them: a pre-release such as `2.1.3-rc.1` or an out-of-order `2.1.1` after `2.1.2` would have replaced the image on every saw, since MTConnect-SmartSaw pins `mosquitto:2.1` and Watchtower follows it. A hotfix to an older minor (`2.0.23`) now moves only its own minor tag. Each release still gets its `X.Y.Z` tag; there is no major (`X`) tag.
- Broker 2.1.3 (security release) and 2.1.4, from upstream:
    - Fix out-of-bounds memory access and possible remote code execution in the built-in websockets handling. SmartSaw configs use no websockets listener.
    - Fix authentication bypass when password hash functions fail with OpenSSL 4.0 FIPS.
    - Fix a dynamic security crash after a deleted role is referenced, and a `mosquitto_ctrl` crash against a malicious broker.
    - 2.1.4: fix legacy sha512 passwords always being rejected (a 2.1.3 regression).
- Broker 2.1 behaviour that affects SmartSaw `mosquitto.conf` and `mosq_bridge.conf`:
    - `password_file` and `acl_file` still work but are deprecated in favour of the `password-file` and `acl-file` plugins; they will be removed in 3.0.
    - An invalid password or ACL file now makes the broker quit when the configuration is reloaded.
    - `max_packet_size` now defaults to 2,000,000 bytes.

## [2.0.23] 2026/12/09 - Max Harris
### Changed
- Pinned the base image to `eclipse-mosquitto:2.0.23-openssl` instead of the floating `openssl` tag, so the recorded version matches the built version. Upstream publishes no 2.1.x `openssl` image; the `openssl` tag tracks the 2.0 series.
- Broker:
    - Fix handling of disconnected sessions for `per_listener_settings true`.
    - Check return values of openssl `*_get_ex_data()` and `*_set_ex_data()` to prevent a possible crash. Closes #3389.
    - Check return value of openssl `ASN1_string_[get0_]data()` functions for NULL, preventing a crash on incorrect certificate handling. Closes #3390.
    - Fix potential crash on startup if a malicious/corrupt persistence file from mosquitto 1.5 or earlier is loaded. Closes #3439.
    - Limit auto_id_prefix to 50 characters. Closes #3440.
    - Fix max_connections not being honoured on websockets listeners. Closes #3455.
    - Fix outgoing maximum-packet-size limit check. Closes #3503.
    - Fix creation of log and runtime directories in systemd unit files. Closes #3344.
    - Fix will messages being incorrectly delayed if a client set session-expiry-interval=0 when using will-delay-interval>0. Closes #3505.
- Library:
    - Fix mosquitto_loop_start() leaving the mosq struct in an invalid state if thread creation fails. Closes #3496.
    - Reject payloads>65535 bytes in mosquitto_will_set().

### Security
- Fix case where use of a specific will delay interval could cause all delayed wills to be suppressed.
- Fix potential authentication bypass due to not checking failing password hash functions for OpenSSL 4.0 when using the FIPS module and where the passwords were <8 characters long.
- Fix potential crash in the dynamic security plugin if createClient/modifyClient/createGroup/modifyGroup was called with a role array, a role in that array was later deleted, and a further dynsec change was made without restarting the broker.
- Fix crashes in mosquitto_ctrl if connecting to a malicious broker.
- Fix libmosquitto not rejecting Will payloads>65535. Larger payloads would result in <65535 bytes of uninitialised heap memory being transmitted.

## [2.1.2] 2026/05/04 - Max Harris
### Changed
- 2.1.0 and two patches have been released upstream. 
- Note (2026/12/09): this repo's image did not move to 2.1.x. The `eclipse-mosquitto:openssl` base tag stayed on the 2.0 series (2.0.22 at the time of this entry). The deprecations below are recorded ahead of an eventual move to 2.1/3.0.

### Deprecated
- The acl_file option is deprecated in favour of the acl-file plugin, which is the same code but moved into a plugin. The acl_file option will be removed in 3.0. 
- The password_file option is deprecated in favour of the password-file plugin, which is the same code but moved into a plugin. The password_file option will be removed in 3.0. 
- The per_listener_settings option is deprecated in favour of the new listener specific options. The per_listener_settings option will be removed in 3.0.

## [2.0.22] 2025/09/08 - Max Harris
### Changed
- Broker:
    - Windows: Fix broker crash on startup if using log_dest stdout
    - Bridge: Fix idle_timeout never occurring for lazy bridges.
    - Fix case where max_queued_messages = 0 was not treated as unlimited. Closes #3244.
    - Fix --version exit code and output. Closes #3267.
    - Fix crash on receiving a $CONTROL message over a bridge, if per_listener_settings is set true and the bridge is carrying out topic remapping. Closes #3261.
    - Fix incorrect reference clock being selected on startup on Linux. Closes #3238.
    - Fix reporting of client disconnections being incorrectly attributed to "out of memory". Closes #3253.
    - Fix compilation when using WITH_OLD_KEEPALIVE. Closes #3250.
    - Add Windows linker file for the broker to the installer. Closes #3269.
    - Fix Websockets PING not being sent on Windows. Closes #3272.
    - Fix problems with secure websockets. Closes #1211.
    - Fix crash on exit when using WITH_EPOLL=no. Closes #3302.
    - Fix clients being incorrectly expired when they have keepalive == max_keepalive. Closes #3226, #3286.

## [2.0.21] 2025/03/27 - Max Harris
### Changed
- Broker:
    - Fix clients sending a RESERVED packet not being quickly disconnected. Closes #2325.
    - Fix bind_interface producing an error when used with an interface that has an IPv6 link-local address and no other IPv6 addresses. Closes #2696.
    - Fix mismatched wrapped/unwrapped memory alloc/free in properties. Closes #3192.
    - Fix allow_anonymous false not being applied in local only mode. Closes #3198.
    - Add retain_expiry_interval option to fix expired retained message not being removed from memory if they are not subscribed to. Closes #3221.
    - Produce an error if invalid combinations of cafile/capath/certfile/keyfile are used. Closes #1836. Closes #3130.
    - Backport keepalive checking from develop to fix problems in current implementation. Closes #3138.
- Client library:
    - Fix potential deadlock in mosquitto_sub if -W is used. Closes #3175.
- Apps:
    - mosquitto_ctrl dynsec now also allows -i to specify a clientid as well as -c. This matches the documentation which states -i. Closes #3219.
    - Fix threads linking on Windows for static libmosquitto library Closes #3143
- Build:
    - Fix Windows builds not having websockets enabled.
    - Add tzdata to docker images
- Tests:
    - Fix 08-ssl-connect-cert-auth-expired and 08-ssl-connect-cert-auth-revoked tests when under load. Closes #3208.

## [2.0.20] 2025/01/06 - Max Harris
### Changed
- This is a bugfix release.
- Broker:
    - Fix QoS 1 / QoS 2 publish incorrectly returning "no subscribers". Closes #3128.
    - Open files with appropriate access on Windows. Closes #3119.
    - Don't allow invalid response topic values.
    - Fix some strict protocol compliance issues. Closes #3052.
- Client library:
    - Fix cmake build on OS X. Closes #3125.
- Build:
    - Fix build on NetBSD

## [2.0.19] 2024/10/07 - Max Harris
### Changed
- This is a security and bugfix release.
- Security: - Fix mismatched subscribe/unsubscribe with normal/shared topics. 
    - Fix crash on bridge using remapped topic being sent a crafted packet. 
    - Don't allow SUBACK with missing reason codes in client library.
- Broker: 
    - Fix assert failure when loading a persistence file that contains subscriptions with no client id. 
    - Fix local bridges being incorrectly expired when persistent_client_expiration is in use. 
    - Fix use of CLOCK_BOOTTIME for getting time. Closes #3089.
    - Fix mismatched subscribe/unsubscribe with normal/shared topics.
    - Fix crash on bridge using remapped topic being sent a crafted packet.
- Client library: 
    - Fix some error codes being converted to string as "unknown". Closes #2579. 
    - Clear SSL error state to avoid spurious error reporting. Closes #3054. - Fix "payload format invalid" not being allowed as a PUBREC reason code. - Don't allow SUBACK with missing reason codes.

## [2.0.18] 2023/12/27 - Max Harris
### Changed
Approved the init release of the 2.0.18 eclipse-mosquitto version.
