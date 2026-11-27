package br.com.conectaplus.api.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
public class RecoveryMailService {
    private final JavaMailSender sender;
    private final String from;
    private final boolean enabled;

    public RecoveryMailService(JavaMailSender sender,
            @Value("${app.mail.from:}") String from,
            @Value("${app.mail.enabled:false}") boolean enabled) {
        this.sender = sender;
        this.from = from;
        this.enabled = enabled;
    }

    public boolean available() { return enabled && !from.isBlank(); }

    public void send(String email, String token) {
        var message = new SimpleMailMessage();
        message.setFrom(from);
        message.setTo(email);
        message.setSubject("Conecta+ — recuperação de senha");
        message.setText("Cole este código na tela de recuperação do Conecta+. Ele expira em 15 minutos e só pode ser usado uma vez.\n\n"
                + token + "\n\nSe você não solicitou a recuperação, ignore esta mensagem.");
        sender.send(message);
    }
}
