package ch.instantfeedback.feedback;

import ch.instantfeedback.account.AccountService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

/** Role CONSUMER: the feedback I sent, and whether my name is shown on each one. */
@RestController
@RequestMapping("/api/v1/account/feedbacks")
public class MyFeedbackController {

    public record Visibility(@NotNull Boolean showName) {
    }

    private final FeedbackService service;
    private final AccountService accounts;

    public MyFeedbackController(FeedbackService service, AccountService accounts) {
        this.service = service;
        this.accounts = accounts;
    }

    @GetMapping
    public List<MyFeedback> mine(@RequestHeader(value = "Authorization", required = false) String authorization) {
        return service.mine(accounts.requireUser(authorization));
    }

    @PutMapping("/{feedbackId}/visibility")
    public MyFeedback setVisibility(@PathVariable UUID feedbackId,
                                    @RequestHeader(value = "Authorization", required = false) String authorization,
                                    @Valid @RequestBody Visibility visibility) {
        UUID userId = accounts.requireUser(authorization);
        return service.setNameVisible(userId, feedbackId, visibility.showName(),
                accounts.get(userId).getDisplayName());
    }
}
