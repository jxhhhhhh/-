
import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;

public class DownloadDependencies {

    public static void main(String[] args) {
        String[][] dependencies = {
            {"https://repo.maven.apache.org/maven2/mysql/mysql-connector-java/8.0.33/mysql-connector-java-8.0.33.jar", "mysql-connector-java-8.0.33.jar"},
            {"https://maven.aliyun.com/repository/public/mysql/mysql-connector-java/8.0.33/mysql-connector-java-8.0.33.jar", "mysql-connector-java-8.0.33.jar"},
            {"https://central.sonatype.com/maven2/mysql/mysql-connector-java/8.0.33/mysql-connector-java-8.0.33.jar", "mysql-connector-java-8.0.33.jar"}
        };

        File libDir = new File("lib");
        if (!libDir.exists()) {
            libDir.mkdirs();
        }

        System.out.println("Downloading MySQL Connector...");
        boolean downloaded = false;
        for (int i = 0; i < dependencies.length && !downloaded; i++) {
            String url = dependencies[i][0];
            String fileName = dependencies[i][1];
            File outputFile = new File(libDir, fileName);

            try {
                System.out.println("Trying: " + url);
                downloadFile(url, outputFile);
                System.out.println("Saved to: " + outputFile.getAbsolutePath());
                downloaded = true;
            } catch (Exception e) {
                System.out.println("Failed: " + e.getMessage());
            }
        }

        if (!downloaded) {
            System.out.println("\nWARNING: MySQL Connector could not be downloaded.");
            System.out.println("Please manually download it from:");
            System.out.println("https://dev.mysql.com/downloads/connector/j/");
            System.out.println("and place it in the lib/ directory.");
        } else {
            System.out.println("\nDownload completed!");
        }
    }

    private static void downloadFile(String urlString, File outputFile) throws Exception {
        URL url = new URL(urlString);
        HttpURLConnection connection = (HttpURLConnection) url.openConnection();
        connection.setRequestMethod("GET");
        connection.setConnectTimeout(30000);
        connection.setReadTimeout(30000);
        connection.setRequestProperty("User-Agent", "Mozilla/5.0");

        try (InputStream inputStream = connection.getInputStream(); FileOutputStream outputStream = new FileOutputStream(outputFile)) {

            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = inputStream.read(buffer)) != -1) {
                outputStream.write(buffer, 0, bytesRead);
            }
        } finally {
            connection.disconnect();
        }
    }
}
