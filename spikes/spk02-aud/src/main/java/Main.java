import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.*;
import java.time.LocalDateTime;
import java.util.*;

/**
 * SafeAI Shield - Prueba de concepto SPK-02.
 * Audita el firewall, los puertos abiertos y los permisos de la clave privada,
 * y firma el informe con ECDSA (EC 256 + SHA-256).
 *
 */
public class Main {
    public static void main(String[] args) throws Exception {
        List<String> reportLines = new ArrayList<>();
        String keyFilePath = "C:\\dev\\audit-test\\private-key.txt";

        // Comandos de Windows que se ejecutan desde Java
        ProcessBuilder ports = new ProcessBuilder("netstat", "-an");
        ProcessBuilder firewall = new ProcessBuilder("netsh", "advfirewall", "show", "allprofiles", "state");
        ProcessBuilder filePer = new ProcessBuilder("icacls", keyFilePath);

        // ===== 1. FIREWALL =====
        Process processFirewall = firewall.start();
        List<String> results = new ArrayList<>();   // Ej.: "Public: ON"

        try (BufferedReader readerFirewall = new BufferedReader(new InputStreamReader(processFirewall.getInputStream()))) {
            String currentProfile = "";
            String line;

            while ((line = readerFirewall.readLine()) != null) {
                String trimmed = line.trim();

                if (trimmed.endsWith("Profile Settings:")) {     // Ej.: "Public Profile Settings:"
                    String[] words = trimmed.split("\\s+");
                    currentProfile = words[0];
                }

                if (trimmed.startsWith("State")) {               // Ej.: "State      ON"
                    String[] words = trimmed.split("\\s+");
                    String lastWord = words[words.length - 1];
                    results.add(currentProfile + ": " + lastWord);
                }
            }
        }
        processFirewall.waitFor();

        // Perfiles desactivados
        List<String> offProfiles = new ArrayList<>();
        for (String result : results) {
            if (result.endsWith("OFF")) {
                offProfiles.add(result.split(":")[0]);
            }
        }

        if (results.size() != 3) {
            reportLines.add("Firewall: ERROR - no se pudo leer el estado (encontrados " + results.size() + " de 3 perfiles)");
        } else if (!offProfiles.isEmpty()) {
            reportLines.add("Firewall: AVISO - perfil(es) desactivado(s): " + String.join(", ", offProfiles));
        } else {
            reportLines.add("Firewall: OK - todos los perfiles activos (Domain, Private, Public)");
        }

        // ===== 2. PUERTOS ABIERTOS =====
        Process processPorts = ports.start();
        Set<String> openPorts = new TreeSet<>();   // Sin duplicados
        List<String> notAllowed = new ArrayList<>();
        List<String> allowed = new ArrayList<>();
        List<String> allowedPorts = List.of("443", "80", "8080");   // Lista blanca

        try (BufferedReader readerPorts = new BufferedReader(new InputStreamReader(processPorts.getInputStream()))) {
            String line;

            while ((line = readerPorts.readLine()) != null) {
                String trimmed = line.trim();
                if (trimmed.contains("LISTENING")) {
                    String[] words = trimmed.split("\\s+");
                    String address = words[1];
                    int pos = address.lastIndexOf(":");
                    // Se ignoran las direcciones locales (solo accesibles desde el propio equipo)
                    if (!address.startsWith("127.") && !address.startsWith("[::1]")) {
                        String port = address.substring(pos + 1);
                        openPorts.add(port);
                    }
                }
            }

            if (openPorts.isEmpty()) {
                reportLines.add("Puertos abiertos: ERROR - no se pudo leer netstat (sin líneas LISTENING)");
            } else {
                for (String port : openPorts) {
                    if (allowedPorts.contains(port)) {
                        allowed.add(port);
                    } else {
                        notAllowed.add(port);
                    }
                }
                if (notAllowed.isEmpty()) {
                    reportLines.add("Puertos abiertos: OK - abiertos y permitidos: " + String.join(", ", allowed));
                } else {
                    reportLines.add("Puertos abiertos: AVISO - puertos no esperados: " + String.join(", ", notAllowed));
                }
            }
        }
        processPorts.waitFor();

        // ===== 3. PERMISOS DE LA CLAVE PRIVADA =====
        Process processFilePer = filePer.start();
        List<String> notAllowedGroups = new ArrayList<>();
        List<String> allowedGroups = new ArrayList<>();   // Solo SYSTEM y Administrators

        try (BufferedReader readerFilePer = new BufferedReader(new InputStreamReader(processFilePer.getInputStream()))) {
            String line;

            while ((line = readerFilePer.readLine()) != null) {
                String trimmed = line.trim();
                int pos = trimmed.lastIndexOf(":");             // Ej.: "BUILTIN\Users:(I)(RX)"
                if (pos == -1) continue;
                String permission = trimmed.substring(0, pos);
                String name = permission.substring(permission.lastIndexOf("\\") + 1);
                if (permission.endsWith("Administrators") || permission.endsWith("SYSTEM")) {
                    allowedGroups.add(name);
                } else {
                    notAllowedGroups.add(name);
                }
            }

            if (notAllowedGroups.isEmpty() && allowedGroups.isEmpty()) {
                reportLines.add("Permisos del archivo: ERROR - archivo no encontrado: " + keyFilePath);
            } else if (!notAllowedGroups.isEmpty()) {
                reportLines.add("Permisos del archivo: AVISO - acceso demasiado amplio: " + String.join(", ", notAllowedGroups));
            } else {
                reportLines.add("Permisos del archivo: OK - solo SYSTEM y Administrators tienen acceso");
            }
        }
        processFilePer.waitFor();

        // ===== 4. INFORME =====
        String report = "=== SafeAI Shield - Informe de auditoría NIST CSF ===\n"
                + "Fecha: " + LocalDateTime.now().withNano(0) + "\n"
                + String.join("\n", reportLines);
        System.out.println(report);

        // ===== 5. FIRMA DIGITAL =====
        System.out.println("\n===== FIRMA =====");

        // Par de claves EC de 256 bits (nuevo en cada ejecución)
        KeyPairGenerator generator = KeyPairGenerator.getInstance("EC");
        generator.initialize(256);
        KeyPair pair = generator.generateKeyPair();
        PrivateKey privateKey = pair.getPrivate();
        PublicKey publicKey = pair.getPublic();

        // Firmar con la clave privada
        byte[] data = report.getBytes(StandardCharsets.UTF_8);
        Signature signer = Signature.getInstance("SHA256withECDSA");
        signer.initSign(privateKey);
        signer.update(data);
        byte[] signature = signer.sign();

        // Base64 para mostrar los bytes como texto
        Base64.Encoder b64 = Base64.getEncoder();
        String publicKeyB64 = b64.encodeToString(publicKey.getEncoded());
        String signatureB64 = b64.encodeToString(signature);

        System.out.println("Algoritmo    : SHA256withECDSA (EC 256)");
        System.out.println("Clave pública: " + publicKeyB64);
        System.out.println("Firma        : " + signatureB64);

        // Verificar con la clave pública
        Signature verifier = Signature.getInstance("SHA256withECDSA");
        verifier.initVerify(publicKey);
        verifier.update(data);
        System.out.println("Verificada   : " + verifier.verify(signature));

        // Simular manipulación: alguien oculta un AVISO
        String tampered = report.replace("AVISO", "OK");
        Signature verifierTampered = Signature.getInstance("SHA256withECDSA");
        verifierTampered.initVerify(publicKey);
        verifierTampered.update(tampered.getBytes(StandardCharsets.UTF_8));
        System.out.println("Manipulada   : " + verifierTampered.verify(signature));

        // ===== 6. GUARDAR =====
        Path outDir = Path.of("C:\\dev\\audit-test");
        Files.writeString(outDir.resolve("audit-report.txt"), report, StandardCharsets.UTF_8);
        Files.writeString(outDir.resolve("audit-report.sig"), signatureB64);
        Files.writeString(outDir.resolve("public-key.txt"), publicKeyB64);
        System.out.println("Guardado en  : " + outDir);
    }
}