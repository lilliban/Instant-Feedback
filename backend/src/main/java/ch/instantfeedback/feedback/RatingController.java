package ch.instantfeedback.feedback;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/** Public endpoint (role ANON). */
@RestController
@RequestMapping("/api/v1/ratings")
public class RatingController {

    private final FeedbackService service;

    public RatingController(FeedbackService service) {
        this.service = service;
    }

    @GetMapping
    public List<RatingSummary> ratings() {
        return service.ratings();
    }
}
