class Mips64ElfBinutils < Formula
  desc "GNU binutils targeting the Nintendo 64's MIPS architecture"
  homepage "https://www.gnu.org/software/binutils/"
  url "https://ftpmirror.gnu.org/gnu/binutils/binutils-2.46.1.tar.bz2"
  mirror "https://ftp.gnu.org/gnu/binutils/binutils-2.46.1.tar.bz2"
  sha256 "324ed40ada2633a28eaa5d104ca5db165fd3cc3162cc1d48a7b7fa9c932da439"
  license all_of: ["GPL-2.0-or-later", "GPL-3.0-or-later", "LGPL-2.0-or-later", "LGPL-3.0-only"]

  depends_on "pkgconf" => :build
  depends_on :macos
  depends_on "zstd"
  uses_from_macos "zlib"

  def install
    args = %W[
      --target=mips64-elf
      --with-arch=vr4300
      --with-system-zlib
      --with-zstd
      --includedir=#{include}/mips64-elf-binutils
      --infodir=#{info}/mips64-elf-binutils
      --libdir=#{lib}/mips64-elf-binutils
      --enable-64-bit-bfd
      --disable-debug
      --disable-dependency-tracking
      --disable-gdb
      --disable-gdbserver
      --disable-gprofng
      --disable-multilib
      --disable-nls
      --disable-werror
    ]

    mkdir "build" do
      system "../configure", *std_configure_args, *args
      system "make"
      system "make", "install"
    end
  end

  test do
    (testpath/"smoke.s").write <<~ASM
      .text
      .globl _start
      _start:
        nop
    ASM
    system bin/"mips64-elf-as", "-march=vr4300", "-o", "smoke.o", "smoke.s"
    system bin/"mips64-elf-ld", "-e", "_start", "-o", "smoke.elf", "smoke.o"
    assert_match "ELF 32-bit MSB executable, MIPS", shell_output("file smoke.elf")
  end
end
