/*
 * Test-only direct SunPKCS11 provider interoperability probe.
 *
 * This uses an explicit NSS library and synthetic SQL database. It verifies
 * provider keystore login plus SHA256withRSA sign/verify and is labelled as
 * provider interoperability, not AutoFirma document signing.
 */

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.security.PrivateKey;
import java.security.Provider;
import java.security.Security;
import java.security.Signature;
import java.security.cert.Certificate;
import java.security.cert.X509Certificate;
import java.util.Collections;
import java.util.List;

public final class NssProviderProbe {

    private NssProviderProbe() {
    }

    public static void main(final String[] args) throws Exception {
        String configPath = null;
        String password = null;
        String expectedAlias = null;
        for (int i = 0; i < args.length; i++) {
            if ("--config".equals(args[i]) && i + 1 < args.length) {
                configPath = args[++i];
            }
            else if ("--password".equals(args[i]) && i + 1 < args.length) {
                password = args[++i];
            }
            else if ("--alias".equals(args[i]) && i + 1 < args.length) {
                expectedAlias = args[++i];
            }
            else {
                throw new IllegalArgumentException("unknown argument: " + args[i]);
            }
        }
        if (configPath == null || password == null || expectedAlias == null) {
            throw new IllegalArgumentException(
                "usage: NssProviderProbe --config FILE --password VALUE --alias NAME");
        }

        System.out.println("PROVIDER_JAVA_VERSION=" + System.getProperty("java.version"));
        System.out.println("PROVIDER_TEST=provider-interoperability-not-autofirma-signing");
        System.out.println("PROVIDER_CONFIG=" + configPath);
        System.err.println("PROVIDER_PASSWORD_LENGTH=" + password.length());

        final Provider base = Security.getProvider("SunPKCS11");
        if (base == null) {
            System.out.println("PROVIDER_STAGE=provider-lookup");
            System.out.println("PROVIDER_ERROR=no SunPKCS11 provider in this JDK");
            System.out.println("PROVIDER_RESULT=FAILED");
            System.exit(5);
            return;
        }

        Provider configured;
        try {
            final Method configure = Provider.class.getMethod("configure", String.class);
            configured = (Provider) configure.invoke(base, configPath);
        }
        catch (final InvocationTargetException e) {
            final Throwable cause = e.getCause() == null ? e : e.getCause();
            System.out.println("PROVIDER_STAGE=provider-configure");
            System.out.println("PROVIDER_ERROR=" + cause.getClass().getName() + ":"
                + String.valueOf(cause.getMessage()));
            System.out.println("PROVIDER_RESULT=FAILED");
            System.exit(5);
            return;
        }
        catch (final Throwable t) {
            System.out.println("PROVIDER_STAGE=provider-configure");
            System.out.println("PROVIDER_ERROR=" + t.getClass().getName() + ":"
                + String.valueOf(t.getMessage()));
            System.out.println("PROVIDER_RESULT=FAILED");
            System.exit(5);
            return;
        }
        System.out.println("PROVIDER_NAME=" + configured.getName());
        Security.addProvider(configured);

        KeyStore keyStore;
        try {
            keyStore = KeyStore.getInstance("PKCS11", configured);
            keyStore.load(null, password.toCharArray());
        }
        catch (final Throwable t) {
            System.out.println("PROVIDER_STAGE=keystore-load");
            System.out.println("PROVIDER_ERROR=" + t.getClass().getName() + ":"
                + String.valueOf(t.getMessage()));
            System.out.println("PROVIDER_RESULT=FAILED");
            System.exit(4);
            return;
        }

        final List<String> aliases = Collections.list(keyStore.aliases());
        System.out.println("PROVIDER_ALIAS_COUNT=" + aliases.size());
        for (final String alias : aliases) {
            System.out.println("PROVIDER_ALIAS=" + alias);
        }
        if (!aliases.contains(expectedAlias)) {
            System.out.println("PROVIDER_STAGE=alias-missing");
            System.out.println("PROVIDER_EXPECTED_ALIAS=" + expectedAlias);
            System.out.println("PROVIDER_RESULT=FAILED");
            System.exit(3);
            return;
        }

        try {
            if (!keyStore.isKeyEntry(expectedAlias)) {
                throw new IllegalStateException("alias is not a key entry: " + expectedAlias);
            }
            final PrivateKey key = (PrivateKey) keyStore.getKey(expectedAlias, password.toCharArray());
            final Certificate cert = keyStore.getCertificate(expectedAlias);
            if (key == null || !(cert instanceof X509Certificate)) {
                throw new IllegalStateException("missing private key or X.509 certificate for alias");
            }
            System.out.println("PROVIDER_CERT_SUBJECT="
                + ((X509Certificate) cert).getSubjectX500Principal().getName());
            final byte[] data = "autofirma direct provider interoperability fixture"
                .getBytes(StandardCharsets.UTF_8);
            final Signature signer = Signature.getInstance("SHA256withRSA");
            signer.initSign(key);
            signer.update(data);
            final byte[] signature = signer.sign();
            final Signature verifier = Signature.getInstance("SHA256withRSA");
            verifier.initVerify(cert);
            verifier.update(data);
            final boolean verified = verifier.verify(signature);
            System.out.println("PROVIDER_ALGORITHM=SHA256withRSA");
            System.out.println("PROVIDER_SIGNATURE_BYTES=" + signature.length);
            System.out.println("sign/verify=" + (verified ? "OK" : "FAILED"));
            if (!verified) {
                System.out.println("PROVIDER_STAGE=sign-verify");
                System.out.println("PROVIDER_RESULT=FAILED");
                System.exit(6);
                return;
            }
        }
        catch (final Throwable t) {
            System.out.println("PROVIDER_STAGE=sign-verify");
            System.out.println("PROVIDER_ERROR=" + t.getClass().getName() + ":"
                + String.valueOf(t.getMessage()));
            System.out.println("PROVIDER_RESULT=FAILED");
            System.exit(6);
            return;
        }

        System.out.println("PROVIDER_RESULT=OK");
        System.out.flush();
    }
}
