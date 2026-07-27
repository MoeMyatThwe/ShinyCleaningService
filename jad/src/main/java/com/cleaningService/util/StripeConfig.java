package com.cleaningService.util;

import com.stripe.Stripe;

public class StripeConfig {

    public static void initialize() {
        Stripe.apiKey = Config.STRIPE_SECRET_KEY;
    }

}