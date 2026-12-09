package ch.instantfeedback.companies;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@Service
public class CompanyService {

    private final CompanyRepository repository;
    private final CategoryRepository categories;
    private final PlaceVerifier placeVerifier;

    public CompanyService(CompanyRepository repository, CategoryRepository categories,
                          PlaceVerifier placeVerifier) {
        this.repository = repository;
        this.categories = categories;
        this.placeVerifier = placeVerifier;
    }

    /**
     * Adds a company that is not in the database yet. The map service must confirm
     * the address first. Same name and address returns the existing company.
     * Not transactional on purpose: no database connection is held during the map call.
     */
    public CompanyResponse create(CreateCompanyRequest request) {
        String name = request.name().trim();
        String category = request.category().trim().toUpperCase(Locale.ROOT);
        String street = request.street().trim();
        String postalCode = request.postalCode().trim();
        String city = request.city().trim();

        if (!categories.existsById(category)) {
            throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_ENTITY,
                    "Unknown category: " + category);
        }

        var existing = repository
                .findFirstByNameIgnoreCaseAndStreetIgnoreCaseAndPostalCodeIgnoreCaseAndCityIgnoreCase(
                        name, street, postalCode, city);
        if (existing.isPresent()) {
            return CompanyResponse.from(existing.get());
        }

        VerifiedPlace place = placeVerifier.verify(street, postalCode, city)
                .orElseThrow(() -> new PlaceNotFoundException(street, postalCode, city));

        Company company = new Company(UUID.randomUUID(), name, category, street, postalCode,
                city, place, Instant.now());
        return CompanyResponse.from(repository.save(company));
    }

    @Transactional(readOnly = true)
    public List<CompanyResponse> search(String query, String category, Double lat, Double lon) {
        String q = query == null ? "" : query.trim();
        String c = category == null ? "" : category.trim();
        List<Company> found = (lat == null || lon == null)
                ? repository.search(q, c)
                : repository.searchNearby(q, c, lat, lon, Math.cos(Math.toRadians(lat)));
        return found.stream().map(CompanyResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public CompanyResponse get(UUID id) {
        return repository.findById(id)
                .map(CompanyResponse::from)
                .orElseThrow(() -> new CompanyNotFoundException(id));
    }
}
