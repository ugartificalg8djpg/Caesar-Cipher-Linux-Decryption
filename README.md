<div align="center">

# Linux: Decrypting an Encrypted Message

**Breaking a Caesar cipher and recovering an AES-256 encrypted file using only the command line, completed as part of the Google Cybersecurity Professional Certificate**

![Linux](https://img.shields.io/badge/Linux-Bash-FCC624?style=for-the-badge&logo=linux&logoColor=white)
![OpenSSL](https://img.shields.io/badge/OpenSSL-AES--256--CBC-721412?style=for-the-badge&logo=openssl&logoColor=white)
![Cipher](https://img.shields.io/badge/Cipher-Caesar_Shift_3-1E90FF?style=for-the-badge)
![Focus](https://img.shields.io/badge/Focus-Key_Management-A22846?style=for-the-badge)
![Google](https://img.shields.io/badge/Google-Cybersecurity_Certificate-34A853?style=for-the-badge&logo=google&logoColor=white)

---

</div>

## The Task

Every file in my home folder had been encrypted, and a note said the data could only be recovered by solving a cipher. The job was to find a hidden clue on the system, break the cipher inside it, and use what it revealed to decrypt the locked file.

It plays out like a small ransomware incident: files locked, a note left behind. The difference is that the way back in was hidden on the system itself.

## How I Solved It

| Step | Command | What it did |
|---|---|---|
| **1. Explore** | `ls`, `cat README.txt` | Found `Q1.encrypted`, `README.txt` and a `caesar` folder. The note pointed to a hidden file in `caesar` |
| **2. Investigate** | `cd caesar`, `ls -a` | Files starting with `.` are hidden. `-a` revealed `.leftShift3`, and the name gave away the key: shift three |
| **3. Decode** | `tr "d-za-cD-ZA-C" "a-zA-Z"` | Moved every letter back three places, revealing the OpenSSL command needed to recover the file |
| **4. Recover** | `openssl aes-256-cbc ... -d` | Decrypted `Q1.encrypted` into `Q1.recovered` and confirmed the message was readable |

Every command, in order, is in [`commands.sh`](./commands.sh).

<p align="center"><img src="screenshots/02-find-hidden-file.png" width="640" alt="ls -a revealing the hidden .leftShift3 file and its scrambled contents"></p>

### Breaking the cipher

Before running anything, I checked the idea by hand on the first few words:

| Encrypted | Shift each letter back 3 | Decoded |
|---|---|---|
| `Lq` | L → I, q → n | In |
| `rughu` | r → o, u → r, g → d, h → e, u → r | order |
| `wr` | w → t, r → o | to |

Once the shift held, one line decoded the whole file:

```bash
cat .leftShift3 | tr "d-za-cD-ZA-C" "a-zA-Z"
```

`tr` swaps each character in the first list for the one in the same position in the second, so `d` becomes `a`, `e` becomes `b`, and `a` wraps round to `x`. Numbers, spaces and symbols aren't in either list, so they pass through untouched.

<p align="center"><img src="screenshots/03-break-caesar-cipher.png" width="640" alt="tr decoding the Caesar cipher to reveal the openssl command"></p>

### Reading the OpenSSL command

```bash
openssl aes-256-cbc -pbkdf2 -a -d -in Q1.encrypted -out Q1.recovered -k ettubrute
```

| Part | What it means |
|---|---|
| `aes-256-cbc` | AES with a 256-bit key in Cipher Block Chaining mode. Symmetric: the same key locks and unlocks |
| `-pbkdf2` | Turns the password into a strong key, which makes guessing passwords much slower |
| `-a` | The file is stored as Base64 text |
| `-d` | Decrypt rather than encrypt |
| `-in` / `-out` | The locked file to read, and the new file to write |
| `-k ettubrute` | The password. "Et tu, Brute?" is a nod to Julius Caesar, who gave the cipher its name |

<p align="center"><img src="screenshots/04-decrypt-with-openssl.png" width="640" alt="openssl creating Q1.recovered and cat confirming the file is decrypted"></p>

---

## What I Got Wrong, and What It Taught Me

| What I typed | What went wrong | How I fixed it |
|---|---|---|
| `ls encrypted` | The file is called `Q1.encrypted`. Linux needs the exact name | Ran `ls` on its own to see the real names |
| `cat caesar` | `cat` reads files, and `caesar` is a folder | Used `cd caesar` instead |
| `cat .leftshift3` | Linux is case sensitive: `s` and `S` are different letters | Retyped it as `.leftShift3`, and now use Tab to auto-complete |
| `ls Q1.encrypted` | I was still inside `caesar`, and the file lives in home | Checked the prompt and used `cd ~` |
| `ls Q1.encrypted, README.txt` | The comma became part of the file name | Separated names with spaces only |
| `Q1.encrypted` | A file name on its own isn't a command | Put `ls` or `cat` in front |

Most of these came from one habit: not checking where I was. The prompt shows it (`~` is home, `~/caesar` is inside caesar), and I now check that, or run `pwd`, before working on files.

<details>
<summary>Error screenshots</summary>

<p align="center"><img src="screenshots/05-wrong-name-and-folder.png" width="640" alt="Wrong file name and trying to cat a folder"></p>
<p align="center"><img src="screenshots/06-case-sensitivity.png" width="640" alt=".leftshift3 fails, .leftShift3 works"></p>
<p align="center"><img src="screenshots/07-wrong-directory.png" width="640" alt="Commands failing because they were run from inside the caesar folder"></p>

</details>

---

## Security Takeaways

| Lesson | Why it matters |
|---|---|
| **A Caesar cipher is not protection** | There are only 25 possible shifts, so anyone can try them all in seconds. Here the file name gave the key away. Hiding something isn't securing it |
| **Strong encryption depends on the key** | AES-256 did its job. The password sat on the same system behind a weak cipher, so the data was only as safe as the place the key was kept |
| **Hidden files are not secure files** | One `ls -a` found it. Sensitive files need permissions and access controls, not a name starting with a full stop |
| **Passwords in commands can leak** | `-k ettubrute` puts the password in `.bash_history`. Safer to let OpenSSL prompt for it, or use a protected key file |

## Why This Sits in a GRC Portfolio

ISO/IEC 27001 (control 8.24, Use of cryptography) and UK GDPR Article 32 expect organisations to encrypt sensitive data **and** manage its keys properly. This lab shows strong technology being undone by a weak process around it, which is exactly what audits and control reviews look for. For SOC work, these are the same Linux skills used every day to investigate files and logs on servers.

---

## Skills Demonstrated

![Skill](https://img.shields.io/badge/Linux_Navigation-informational?style=flat-square)
![Skill](https://img.shields.io/badge/Pipes_and_tr-informational?style=flat-square)
![Skill](https://img.shields.io/badge/Classical_Cryptography-informational?style=flat-square)
![Skill](https://img.shields.io/badge/AES--256_with_OpenSSL-informational?style=flat-square)
![Skill](https://img.shields.io/badge/Key_Management-informational?style=flat-square)
![Skill](https://img.shields.io/badge/Troubleshooting-informational?style=flat-square)
![Skill](https://img.shields.io/badge/Documentation-informational?style=flat-square)

---

## Full Report

The step-by-step lab write-up with all seven screenshots: [`Decrypting_an_Encrypted_Message_Lab_Report.pdf`](./Decrypting_an_Encrypted_Message_Lab_Report.pdf)

---

<div align="center">

Part of my portfolio: **[ugartificalg8djpg.github.io](https://ugartificalg8djpg.github.io/)**

</div>
