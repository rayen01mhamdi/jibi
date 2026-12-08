
package com.jibi.account;

import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.stereotype.Controller;

import java.math.BigDecimal;
import java.util.List;

@Controller
public class AccountResolver {

    private final AccountService accountService;

    public AccountResolver(AccountService accountService) {
        this.accountService = accountService;
    }

    @MutationMapping
    public Account createAccount(
            @Argument String name,
            @Argument String type,
            @Argument String currency,
            @Argument BigDecimal initialBalance
    ) {
        return accountService.createAccount(
                name, type, currency, initialBalance
        );
    }

    @QueryMapping
    public List<Account> myAccounts() {
        return accountService.getMyAccounts();
    }

    @QueryMapping
    public Account myAccount(@Argument Long id) {
        return accountService.getMyAccount(id);
    }
@MutationMapping
public Account updateAccount(
        @Argument Long id,
        @Argument String name,
        @Argument String type,
        @Argument String currency
) {
    return accountService.updateAccount(id, name, type, currency);
}

@MutationMapping
public Account deactivateAccount(@Argument Long id) {
    return accountService.deactivateAccount(id);
}

}
