# Testing on your own machines

Read when choosing where to run tests, or before using a VirtualBox VM or Windows Sandbox.

## Where to test, in this order
1. **🖥 Your own VM or Windows Sandbox**, once the owner says it is set up and free to use.
2. **☁ GitHub's free allowance**, for a last check when a pull request is ready. Public repos cost nothing.
3. **🛑 Never paid minutes.** If the free allowance is used up, stop. Say the tests haven't run, mark the work ⚠, and wait for the monthly reset or a free VM. Don't retry, add a payment method or raise a budget.

A managed work PC is still the only proof for BMC, Intune and company policies.

## Which one
| | Windows Sandbox | VirtualBox VM |
|---|---|---|
| Best for | A quick, clean run of a script or installer | Restarts, SYSTEM jobs, several steps, or a certain Windows version |
| Afterwards | Closing it deletes everything | Restore the snapshot |
| Limits | One at a time. Windows Pro, Enterprise or Education. Installed programs on the PC aren't inside it | Needs disk space, updates and its own Windows license |

## Rules
1. **🛑 Ask before touching a VM.** Another person or assistant may be using it. Listing a VM isn't permission to start, stop, change or restore it, and permission lasts for that task only.
2. **📸 Snapshot first, restore after.** `VBoxManage snapshot "<VMName>" take "before-<task>"`, then `VBoxManage snapshot "<VMName>" restore "before-<task>"`. The tool sits in VirtualBox's program folder. 🛑 Restoring throws away everything done since, so check that nobody needs it.
3. **🔌 Cut it off.** Share the project folder read-only and results through a separate folder. Turn networking off unless the test needs it. In Sandbox both are the other way round by default: set `<Networking>Disable</Networking>` and `<ReadOnly>true</ReadOnly>` in the `.wsb` file.
4. **🧪 Same script everywhere.** Run the test script that GitHub runs, with `powershell.exe`, and Pester 5 already copied in.
5. **🔑 No real data or passwords** inside, not even in a snapshot.
6. **📝 Say where it ran:** machine type, Windows version, PowerShell version, and passed or failed.

⚠ Sandbox uses Microsoft's hypervisor, which can slow VirtualBox on the same PC. If VMs become slow after Sandbox is turned on, check that first.

⚠ These steps come from Microsoft's and VirtualBox's documentation and haven't been tried on the owner's machines yet.
