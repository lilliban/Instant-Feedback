package ch.instantfeedback.companies;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class CatalogServiceTest {

    @Test
    void germanIsChosenOnlyWhenTheHeaderAsksForItFirst() {
        assertTrue(CatalogService.isGerman("de"));
        assertTrue(CatalogService.isGerman("de-CH,de;q=0.9,en;q=0.8"));
        assertTrue(CatalogService.isGerman(" DE "));
        assertFalse(CatalogService.isGerman("en"));
        assertFalse(CatalogService.isGerman("en-US,de;q=0.5"));
        assertFalse(CatalogService.isGerman(null));
        assertFalse(CatalogService.isGerman(""));
    }
}
