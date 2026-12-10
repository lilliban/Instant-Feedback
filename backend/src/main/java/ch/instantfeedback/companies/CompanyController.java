package ch.instantfeedback.companies;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

/** Public endpoints (role ANON): no login is needed in the MVP. */
@RestController
@RequestMapping("/api/v1")
public class CompanyController {

    private final CompanyService service;
    private final CatalogService catalog;

    public CompanyController(CompanyService service, CatalogService catalog) {
        this.service = service;
        this.catalog = catalog;
    }

    @GetMapping("/companies")
    public List<CompanyResponse> search(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) Double lat,
            @RequestParam(required = false) Double lon) {
        return service.search(q, category, lat, lon);
    }

    @PostMapping("/companies")
    public ResponseEntity<CompanyResponse> create(@Valid @RequestBody CreateCompanyRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.create(request));
    }

    @GetMapping("/companies/{id}")
    public CompanyResponse get(@PathVariable UUID id) {
        return service.get(id);
    }

    @GetMapping("/companies/{id}/questions")
    public List<QuestionResponse> questions(
            @PathVariable UUID id,
            @RequestHeader(value = "Accept-Language", required = false) String language) {
        // get() answers 404 for an unknown company.
        return catalog.questionsFor(service.get(id).category(), language);
    }

    @GetMapping("/categories")
    public List<CategoryResponse> categories(
            @RequestHeader(value = "Accept-Language", required = false) String language) {
        return catalog.categories(language);
    }
}
