package br.com.conectaplus.api.service;

@org.springframework.context.annotation.Configuration
public class HttpClientConfiguration {
    @org.springframework.context.annotation.Bean
    org.springframework.boot.web.client.RestClientCustomizer boundedHttpRequests() {
        return builder -> {
            var factory = new org.springframework.http.client.SimpleClientHttpRequestFactory();
            factory.setConnectTimeout(5000);
            factory.setReadTimeout(20000);
            builder.requestFactory(factory);
        };
    }
}
