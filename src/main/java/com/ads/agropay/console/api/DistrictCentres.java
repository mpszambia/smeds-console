package com.ads.agropay.console.api;

import com.fasterxml.jackson.core.type.TypeReference;

import java.io.InputStream;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Approximate centre of each district (latitude, longitude), from district-centres.json on the classpath
 * (src/main/resources). Used to place a location on the map while its own position is not recorded.
 * Without the file, nothing is placed approximately.
 */
final class DistrictCentres {

    private static final Map<String, double[]> CENTRES = load();

    private DistrictCentres() {
    }

    private static Map<String, double[]> load() {
        Map<String, double[]> out = new HashMap<>();
        try (InputStream in = DistrictCentres.class.getClassLoader().getResourceAsStream("district-centres.json")) {
            if (in == null) return out;
            // Entries are "District": [latitude, longitude]; anything else (such as the "_source" credit) is skipped.
            Map<String, Object> raw = ApiConfig.MAPPER.readValue(in, new TypeReference<>() { });
            raw.forEach((name, value) -> {
                if (value instanceof List<?> ll && ll.size() == 2 && ll.get(0) instanceof Number a && ll.get(1) instanceof Number b) {
                    out.put(key(name), new double[]{a.doubleValue(), b.doubleValue()});
                }
            });
        } catch (Exception e) {
            System.err.println("[CONSOLE-API] district-centres.json could not be read: " + e.getMessage());
        }
        return out;
    }

    /** "Kapiri Mposhi District" and "kapiri-mposhi" both become "kapirimposhi". */
    static String key(String district) {
        return district == null ? "" : district.toLowerCase(Locale.ROOT).replace("district", "").replaceAll("[^a-z]", "");
    }

    static boolean available() {
        return !CENTRES.isEmpty();
    }

    /**
     * The district's centre, nudged by up to about 2 km in a direction fixed by the location id, so
     * locations in one district don't sit exactly on top of each other. Null when the district is unknown.
     */
    static double[] approximate(String district, long locationId) {
        double[] c = CENTRES.get(key(district));
        if (c == null) return null;
        double angle = (locationId * 2654435761L % 360) * Math.PI / 180;
        double radius = 0.004 + (locationId % 5) * 0.003;
        return new double[]{c[0] + radius * Math.sin(angle), c[1] + radius * Math.cos(angle)};
    }
}
