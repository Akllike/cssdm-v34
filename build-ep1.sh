#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
w=$PWD
src=$w/upstream/cssdm
croot=$w/apt/root
mkdir -p obj
gen=$w/obj
cat > "$gen/cssdm_version_auto.h" <<'H'
#define CSSDM_BUILD_STRING "-ep1-ffa1"
#define CSSDM_BUILD_UNIQUEID "9495102:268-ep1-ffa1"
#define CSSDM_FULL_VERSION "2.1.6-ep1-ffa1"
#define CSSDM_FILE_VERSION 2,1,6,0
H
incs=(-I"$src" -I"$src/sdk" -I"$gen" -I"$w/mm/core" -I"$w/mm/core/sourcehook" -I"$w/sm/public" -I"$w/sm/public/extensions" -I"$w/sm/sourcepawn/include" -I"$w/sm/public/amtl" -I"$w/sm/public/amtl/amtl")
for d in public public/{engine,mathlib,vstdlib,tier0,tier1,dlls} game_shared; do incs+=(-I"$w/sdk/$d"); done
flags=(-m32 -msse -fPIC -fvisibility=hidden -fno-strict-aliasing -O2 "-isystem$w/aold/root/usr/include" "-isystem$w/aold/root/usr/include/x86_64-linux-gnu" "-isystem$croot/usr/include/x86_64-linux-gnu" -isystem /usr/include/x86_64-linux-gnu -DNDEBUG -D_LINUX -DLINUX -DSOURCEMOD_BUILD -DHAVE_STDINT_H -DCSSDM_GENERATED_BUILD -DSE_EPISODEONE=1 -DSE_CSS=6 -DSE_CSGO=11 -DSOURCE_ENGINE=1 -Dstricmp=strcasecmp -D_stricmp=strcasecmp -D_snprintf=snprintf -D_vsnprintf=vsnprintf)
cpp=(-std=gnu++11 -fno-exceptions -fno-rtti -fno-threadsafe-statics -fvisibility-inlines-hidden -Wno-invalid-offset -isystem "$croot/usr/include/x86_64-linux-gnu/c++/14/32")
objects=()
for f in "$src"/cssdm_{callbacks,config,ctrl,detours,events,ffa,main,players,utils,weapons}.cpp "$w/sm/public/smsdk_ext.cpp" "$src/CDetour/detours.cpp" "$src/asm/asm.c"; do
 o="$gen/$(basename "$f").o"; objects+=("$o")
 if [[ ! -f $o || $f -nt $o ]]; then
  echo "Compiling $(basename "$f")"
  if [[ $f == *.c ]]; then gcc "${flags[@]}" "${incs[@]}" -c "$f" -o "$o"; else g++ "${flags[@]}" "${cpp[@]}" "${incs[@]}" -c "$f" -o "$o"; fi
 fi
done
gcc32="$croot/usr/lib/gcc/x86_64-linux-gnu/14/32"
old="$w/aold/root"
libc32="$old/lib32/libc.so.6"
math32="$old/lib32/libm.so.6"
std32="$old/usr/lib32/libstdc++.so.6"
sdk="$w/sdk/linux_sdk"
ld -m elf_i386 -shared --build-id --as-needed -o "$gen/cssdm.ext.2.ep1.so" "$old/usr/lib32/crti.o" "$gcc32/crtbeginS.o" "${objects[@]}" "$sdk/tier1_i486.a" "$sdk/mathlib_i486.a" -L"$sdk" -l:vstdlib_i486.so -l:tier0_i486.so "$std32" "$math32" "$libc32" "$gcc32/libgcc.a" "$gcc32/libgcc_eh.a" "$gcc32/crtendS.o" "$old/usr/lib32/crtn.o"
