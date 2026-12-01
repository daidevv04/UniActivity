package com.example.uniactivity.karate;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import net.masterthought.cucumber.Configuration;
import net.masterthought.cucumber.ReportBuilder;
import org.junit.jupiter.api.Test;

import java.nio.file.Path;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

class ApiTest {

    private static final String BASE = "classpath:com/example/uniactivity/karate/";

    private static final String[] FEATURES = {
            BASE + "auth.feature",
            BASE + "profile.feature",
            BASE + "admin-catalog.feature",
            BASE + "admin-users.feature",
            BASE + "activities.feature",
            BASE + "student.feature",
            BASE + "evidence.feature",
            BASE + "manager.feature",
            BASE + "sse.feature",
            BASE + "report.feature"
    };

    @Test
    void all() {
        String only = System.getProperty("feature");
        String[] paths = only != null && !only.isBlank()
                ? new String[]{BASE + only.trim() + ".feature"} : FEATURES;
        Results results = Runner.path(paths).outputCucumberJson(true).parallel(1);
        generateReport(results, Path.of("target"));
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    static void generateReport(Results results, Path output) {
        List<String> jsonFiles;
        try (var features = results.getFeatureResults()) {
            jsonFiles = features.map(feature -> Path.of(results.getReportDir(),
                    feature.getFeature().getPackageQualifiedName() + ".json").toString()).toList();
        }
        Configuration config = new Configuration(output.toFile(), "UniActivity API Tests");
        assertNotNull(new ReportBuilder(jsonFiles, config).generateReports(),
                "Không tạo được Cucumber Report tại " + output.resolve("cucumber-html-reports"));
    }
}
