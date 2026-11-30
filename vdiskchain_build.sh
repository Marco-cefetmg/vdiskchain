#!/bin/sh
set -x
VTOY_PATH=$PWD

cilog() {
    datestr=$(date +"%Y/%m/%d %H:%M:%S")
    echo "$datestr $*"
}

LOG=$VTOY_PATH/DOC/build.log
[ -f $LOG ] && rm -f $LOG
LOG=/dev/stdout

date +"%Y/%m/%d %H:%M:%S"
echo downloading environment ...

wget -nc -q -O $VTOY_PATH/EDK2/edk2-edk2-stable201911.zip https://codeload.github.com/tianocore/edk2/zip/edk2-stable201911
wget -nc -q -P /opt/ https://github.com/ventoy/vtoytoolchain/releases/download/1.0/gcc-linaro-7.4.1-2019.02-x86_64_aarch64-linux-gnu.tar.xz
wget -nc -q -P /opt/ https://github.com/ventoy/vtoytoolchain/releases/download/1.0/aarch64--uclibc--stable-2020.08-1.tar.bz2
wget -nc -q -P /opt/ https://github.com/ventoy/vtoytoolchain/releases/download/1.0/mips-loongson-gcc7.3-2019.06-29-linux-gnu.tar.gz

date +"%Y/%m/%d %H:%M:%S"
echo downloading environment finish...

cilog "prepare_env ..."
[ -d /opt/gcc-linaro-7.4.1-2019.02-x86_64_aarch64-linux-gnu ] || tar xf /opt/gcc-linaro-7.4.1-2019.02-x86_64_aarch64-linux-gnu.tar.xz  -C /opt
[ -d /opt/aarch64--uclibc--stable-2020.08-1 ] || tar xf /opt/aarch64--uclibc--stable-2020.08-1.tar.bz2  -C /opt
[ -d /opt/mips-loongson-gcc7.3-linux-gnu ] || tar xf /opt/mips-loongson-gcc7.3-2019.06-29-linux-gnu.tar.gz  -C /opt

export PATH=$PATH:/opt/gcc-linaro-7.4.1-2019.02-x86_64_aarch64-linux-gnu/bin:/opt/aarch64--uclibc--stable-2020.08-1/bin:/opt/mips-loongson-gcc7.3-linux-gnu/2019.06-29/bin/:/opt/mips64el-linux-musl-gcc730/bin/

cilog "prepare edk2 ..."
cd $VTOY_PATH/EDK2
rm -rf edk2-edk2-stable201911
unzip edk2-edk2-stable201911.zip > /dev/null
/bin/cp -a ./edk2_mod/edk2-edk2-stable201911  ./
cd edk2-edk2-stable201911
make -j 16 -C BaseTools/ >> $LOG 2>&1 || exit 1
cd -

cilog "build VDiskChain (UEFI) ..."
cd $VTOY_PATH/VDiskChain
wget -q https://github.com/ventoy/Ventoy/releases/download/v1.1.18/ventoy-1.1.18-linux.tar.gz || exit 1
sh ./update_image.sh ./ventoy-1.1.18-linux.tar.gz
sh ./build_image.sh >> $LOG 2>&1 || exit 1

cilog "build VDiskChain (BIOS) ..."
cd $VTOY_PATH/VDiskChain/ipxe-3fe683e/src/
mkdir -p config/local
sh ./build.sh >> $LOG 2>&1 || exit 1

cilog "pack VDiskChain ..."
cd $VTOY_PATH/VDiskChain
sh ./pack.sh || exit 1

echo -e '\n============== SUCCESS ==================\n'
