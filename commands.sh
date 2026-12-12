#!/usr/bin/env bash
# Decrypting an Encrypted Message in Linux
# Google Cybersecurity Professional Certificate lab, Ugonna Ezenekwe
#
# The commands that solved the lab, in order. Run from the lab's home folder.

# 1. Explore the home folder and read the note
ls
cat README.txt

# 2. Find the hidden file (names starting with a full stop are hidden from plain ls)
cd caesar
ls -a
cat .leftShift3

# 3. Break the Caesar cipher: shift every letter back three places
#    d->a, e->b ... a->x, b->y, c->z, for lower and upper case
cat .leftShift3 | tr "d-za-cD-ZA-C" "a-zA-Z"

# 4. Go back home, where the encrypted file lives, and run the revealed command
cd ~
openssl aes-256-cbc -pbkdf2 -a -d -in Q1.encrypted -out Q1.recovered -k ettubrute
ls
cat Q1.recovered

# Safer in real work: leave out -k so OpenSSL prompts for the password
# and it never lands in ~/.bash_history
# openssl aes-256-cbc -pbkdf2 -a -d -in Q1.encrypted -out Q1.recovered
