package ch.instantfeedback.rewards;

import ch.instantfeedback.account.AccountService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;


/** Everything about one user needs a signed-in CONSUMER. */
@RestController
@RequestMapping("/api/v1")
public class RewardController {

    private final RewardService service;
    private final AccountService accounts;

    public RewardController(RewardService service, AccountService accounts) {
        this.service = service;
        this.accounts = accounts;
    }

    @GetMapping("/account/me")
    public RewardService.Overview me(
            @RequestHeader(value = "Authorization", required = false) String authorization) {
        return service.overview(accounts.requireUser(authorization));
    }
}
