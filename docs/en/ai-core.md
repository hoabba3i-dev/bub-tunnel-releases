# AI Core & Smart Transport Finder

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/ai-core.md)

> Rust v1.0.2 · Setup and operating guide

## 1. Pair the nodes first

Install the current official Rust release on each server you own or administer. Open the Manager with `bub` on each server and enter **AI Core**. You need at least two reachable nodes for peer diagnostics; a main node can manage multiple trusted peers.

1. On the main node, open **[P] Pair Nodes → [1] Pair Nodes → Generate Pairing Code**. At first setup, enter the number of remote nodes (for example, 1 or 2).
2. If prompted, select the main node's management IP that the remote node can reach. Review and approve the invitation. Keep the main console open.
3. On the remote node, open **AI Core → [P] Pair Nodes → [1] Pair Nodes → Enter Pairing Code**. Paste the code from the main console there. If this remote node already has a pairing, use **Add Node → Enter Pairing Code** instead.
4. Verify that the consoles report a successful pairing. For additional nodes, use a fresh code generated for each node; the main console advances to the next invitation during initial multi-node setup. To add another node later, use **[P] Pair Nodes → [4] Add Node**.
5. Check **Connection Status** and **Manage Nodes** to verify the intended peer and its identity. Use Manage Nodes to select another peer, rename it, reconnect, or revoke its pairing if needed.

A pairing code is single-use and expires after 3 minutes. Share it only in the trusted peer console, never in a public chat. During invitation setup, the receiving peer needs access to TCP 47831 at the selected management address. Use trusted, narrowly scoped network access; do not disable firewalls or expose unnecessary services. If the code expires or the connection is interrupted, check Connection Status and use a new invitation if needed. Pairing grants a diagnostic scope, not unrestricted production traffic access.

## 2. Enable Behavior Log before testing

Return to the AI Core main menu and select **[4] Behavior Log** if it is OFF. Confirm that it now displays **ON**. This records eligible measurements and enables local periodic performance sampling.

Behavior Log is configured per node pairing. For multiple peers, select each peer through **Pair Nodes → Manage Nodes**, return to AI Core and ensure its Behavior Log is ON. Enable it on both ends of each pairing if you want evidence available for both sides in Server Analysis. Do not select the toggle again when it already shows ON.

With logging OFF, immediate test results can still be displayed, but new eligible results are not saved to the behavior history. Turning it ON later does not reconstruct missing past records.

For adaptive learning, open **[6] History → Learning**, select the intended peer, and use **[R] Resume from now** if learning is paused. Learning requires Behavior Log. The baseline remains active while the adaptive model gathers and validates evidence; pausing learning keeps the history.

## 3. Run the tests

| AI Core menu | How to use it |
| --- | --- |
| [1] Smart Transport Finder | Select a peer, a list such as `1,2`, or `A` for all paired nodes when offered. For standalone Finder, select Reverse or Direct and review the isolated test budget before approving. |
| [2] Live Test → Test Current Tunnel | Tests verified application traffic on an existing authorized tunnel. Use `L` or `R` for the current pair, or `A` / remote node numbers for multiple links. Use only a permitted diagnostic target. |
| [2] Live Test → Compare Transports | Run an isolated comparison of eligible transport candidates after reviewing the scope. |
| [3] Historical Recommendations | Review saved results, provisional/validated recommendations, interactive quality and adaptive recommendations for the selected peers. |
| [5] Server Optimization | Read Server Analysis for both ends: kernel, CPU, available memory, TCP congestion control, socket evidence and service state. Review any separately authorized measured trial before approving it. |
| [6] History | Review Performance History, Live Test History, Optimization History and Learning; Clear History requires confirmation. |
| [7] Network Intelligence | Open Intelligent Diagnosis, Path Analysis or Diagnostic Reports for selected peers. Report export requires confirmation. |

Standalone Finder can compare eligible candidates without a production tunnel when both nodes have approved paired-diagnostic scope. An older tunnel-scoped pairing may require a matching authorized tunnel. Finder uses isolated measurements; Live Test measures application delivery on an authorized existing route. Do not approve a production mapping as a dedicated test endpoint. An active tunnel is required for Test Current Tunnel, not for eligible standalone Finder campaigns.

## 4. Read the results

- **COMPLETE / 4/4:** all four selected isolated rounds for that candidate completed. **NOT TESTED** or an incomplete round is not a pass.
- **PASS in Live Test:** peer authentication and application data were verified for the measured path. A paced test is not a measurement of maximum link capacity, and it does not prove a full tunnel restart.
- **LOW / MODERATE confidence:** provisional ranking; repeat comparable measurements when needed. A relative score of 100% is not a success probability.
- **G1 / G2:** different comparison groups. Some TCP Core, ICMP Echo and IP Spoof isolated tests measure codecs over UDP, not native raw-IP delivery. TLS Mux isolated token-bound TLS does not establish public PKI/CDN behavior. Do not compare unlike scopes as if they were identical.
- **No saved measurements / 0/3:** check the logging preference for the relevant peer and collect matching evidence. For Server Analysis, the indicated evidence window is three matching saved Live Tests within 30 minutes. Use the same route, transport and relevant settings; collect tests on approved idle targets.
- **BBR available** does not mean BBR is active on every tunnel socket. **Certificate unverified** does not prove an invalid certificate. **Delivery unverified** means a management or passive check alone has not established data delivery.
- **Path Analysis** reports the checks actually available at the selected endpoint. DNS, MTU and loss require independent evidence if not measured. Intelligent Diagnosis and Diagnostic Reports use retained evidence and do not automatically run a fresh Live Test.

## 5. Multiple-node example

Pair one main node with two remote nodes. Verify each pairing and enable Behavior Log for each link. From the main node, select both peers (or `A`) in Smart Transport Finder. Read each node's separate completion and recommendation report. Then use Live Test for each authorized existing tunnel and review Historical Recommendations. There is no need to re-pair healthy nodes for each test.

If the second peer is unavailable or returns a deadline error, verify its connection and installed version, then repeat the relevant test. A successful first peer is not evidence that the second peer completed.

## Release verification and limitations

A reported two-peer v1.0.1 acceptance run completed 13 selected carriers × 4 rounds on each peer (104/104 rounds), and Live Test reported PASS on both existing TLS Mux routes (48/48 stability echoes). These results describe that measured run; not every catalog carrier, native raw-IP path, environment or recovery mode was tested. Interactive Manager update acceptance and native ARM64 hardware acceptance remain separate checks.

Diagnostic access does not replace a valid license for a PRO production transport. Use only systems and test targets you are authorized to administer.

## When recommendations disagree with production measurements

Check the peer, transport, measurement scope, timestamp and confidence first. Keep incomplete measurements separate from validated results. Compare equivalent workloads and review the current tunnel's actual health before approving changes. See [troubleshooting](troubleshooting.md).
