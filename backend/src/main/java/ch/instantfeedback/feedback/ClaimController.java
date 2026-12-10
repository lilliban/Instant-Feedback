package ch.instantfeedback.feedback;

import ch.instantfeedback.account.AccountService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Role CONSUMER: take over the feedback sent before signing in. */
@RestController
@RequestMapping("/api/v1/account/claims")
public class ClaimController {

    public record Claims(@NotNull @Size(max = 50) List<@NotNull @Size(max = 100) String> claimTokens) {
    }

    private final FeedbackService service;
    private final AccountService accounts;

    public ClaimController(FeedbackService service, AccountService accounts) {
        this.service = service;
        this.accounts = accounts;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void claim(@RequestHeader(value = "Authorization", required = false) String authorization,
                      @Valid @RequestBody Claims claims) {
        service.claim(accounts.requireUser(authorization), claims.claimTokens());
    }
}
