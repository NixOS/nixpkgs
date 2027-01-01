/*
 * Test-only profile selection probe.
 *
 * It calls the packaged AutoFirma implementation of
 * MozillaKeyStoreUtilities.getMozillaUserProfileDirectory() from autofirma.jar;
 * it does not reimplement profile discovery. Each invocation runs in its own
 * JVM with an explicit -Duser.home synthetic directory.
 */

import java.util.logging.ConsoleHandler;
import java.util.logging.Handler;
import java.util.logging.Level;
import java.util.logging.Logger;

import es.gob.afirma.keystores.mozilla.MozillaKeyStoreUtilities;

public final class ProfileProbe {

    private static final String USE_ENV_VARS = "es.gob.afirma.keystores.mozilla.UseEnvironmentVariables";
    private static final String PROFILES_INI_ENV = "AFIRMA_NSS_PROFILES_INI";

    private ProfileProbe() {
    }

    public static void main(final String[] args) throws Exception {
        configureLogging();

        System.out.println("env " + PROFILES_INI_ENV + "=" + String.valueOf(System.getenv(PROFILES_INI_ENV)));
        System.out.println("env " + USE_ENV_VARS + "=" + String.valueOf(System.getenv(USE_ENV_VARS)));
        System.out.println("prop " + USE_ENV_VARS + "=" + String.valueOf(System.getProperty(USE_ENV_VARS)));
        System.out.println("prop " + PROFILES_INI_ENV + "=" + String.valueOf(System.getProperty(PROFILES_INI_ENV)));
        System.out.println("prop user.home=" + String.valueOf(System.getProperty("user.home")));

        System.out.println("SELECTED_PROFILE_BEGIN");
        String selected = null;
        try {
            selected = MozillaKeyStoreUtilities.getMozillaUserProfileDirectory();
            System.out.println("SELECTED_PROFILE=" + String.valueOf(selected));
        }
        catch (final Throwable error) {
            System.out.println("SELECTED_PROFILE_ERROR=" + error.getClass().getName() + ": " + error.getMessage());
        }
        System.out.println("SELECTED_PROFILE_END");
        System.out.flush();
        System.err.flush();
        System.exit(selected == null ? 3 : 0);
    }

    private static void configureLogging() {
        final Logger root = Logger.getLogger("");
        for (final Handler handler : root.getHandlers()) {
            root.removeHandler(handler);
        }
        final ConsoleHandler handler = new ConsoleHandler();
        handler.setLevel(Level.FINE);
        handler.setFormatter(new java.util.logging.SimpleFormatter() {
            @Override
            public String format(final java.util.logging.LogRecord record) {
                return "log " + record.getLevel() + " " + record.getLoggerName()
                        + " " + formatMessage(record) + System.lineSeparator();
            }
        });
        root.addHandler(handler);
        root.setLevel(Level.FINE);
        Logger.getLogger("es.gob.afirma").setLevel(Level.FINE);
    }
}
