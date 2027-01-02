/*
 * Test-only AutoFirma JAR ELF machine and architecture-filter probe.
 *
 * Exercises the packaged ElfParser directly with a real x86_64 libsoftokn3.so
 * and a synthetic ARM64 ELF. Machine detection is checked before archMatches
 * to avoid a false rejection from a read error. NSS directory discovery and a
 * native ARM64 runtime are out of scope.
 */

import es.gob.afirma.core.misc.Platform;
import es.gob.afirma.keystores.mozilla.bintutil.ElfMachineType;
import es.gob.afirma.keystores.mozilla.bintutil.ElfParser;
import java.io.File;

public final class NssAutodetectProbe {

    private NssAutodetectProbe() {
    }

    private static void fail(final String stage, final String detail, final int code) {
        System.out.println("AUTODETECT_STAGE=" + stage);
        System.out.println("AUTODETECT_DETAIL=" + detail);
        System.out.println("AUTODETECT_RESULT=FAILED");
        System.out.flush();
        System.exit(code);
    }

    public static void main(final String[] args) throws Exception {
        String realElfPath = null;
        String arm64ElfPath = null;
        for (int i = 0; i < args.length; i++) {
            if ("--real-elf".equals(args[i]) && i + 1 < args.length) {
                realElfPath = args[++i];
            }
            else if ("--arm64-elf".equals(args[i]) && i + 1 < args.length) {
                arm64ElfPath = args[++i];
            }
            else {
                throw new IllegalArgumentException("unknown argument: " + args[i]);
            }
        }
        if (realElfPath == null || arm64ElfPath == null) {
            throw new IllegalArgumentException(
                "usage: NssAutodetectProbe --real-elf FILE --arm64-elf FILE");
        }

        System.out.println("AUTODETECT_JAVA_ARCH=" + Platform.getJavaArch());
        System.out.println("AUTODETECT_JAVA_MACHINE=" + Platform.getMachineType());

        final File arm64File = new File(arm64ElfPath);
        final File realFile = new File(realElfPath);
        if (!arm64File.isFile() || !realFile.isFile()) {
            fail("file-check", "missing input ELF file", 6);
            return;
        }

        String stage = "arm64-machine";
        try {
            final ElfMachineType arm64Machine = ElfParser.getMachineType(arm64File);
            System.out.println("AUTODETECT_ARM64_MACHINE=" + arm64Machine.name());
            if (arm64Machine != ElfMachineType.ARM64) {
                fail(stage, "expected ARM64 machine type", 3);
                return;
            }

            stage = "arm64-filter";
            final boolean arm64ArchMatches = ElfParser.archMatches(arm64File);
            System.out.println("AUTODETECT_ARM64_ARCHMATCH=" + arm64ArchMatches);
            if (arm64ArchMatches) {
                fail(stage, "expected ARM64 ELF to be rejected", 4);
                return;
            }

            stage = "real-machine";
            final ElfMachineType realMachine = ElfParser.getMachineType(realFile);
            System.out.println("AUTODETECT_REAL_MACHINE=" + realMachine.name());

            stage = "real-filter";
            final boolean realArchMatches = ElfParser.archMatches(realFile);
            System.out.println("AUTODETECT_REAL_ARCHMATCH=" + realArchMatches);
            if (!realArchMatches) {
                fail(stage, "expected real x86_64 ELF to match", 5);
                return;
            }
        }
        catch (final Throwable t) {
            fail(
                stage,
                t.getClass().getName() + ":" + String.valueOf(t.getMessage()),
                2);
            return;
        }

        System.out.println("AUTODETECT_RESULT=OK");
        System.out.flush();
    }
}
