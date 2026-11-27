package br.com.conectaplus.api.security;
import org.junit.jupiter.api.Test;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.repository.UserAccountRepository;
import org.springframework.test.util.ReflectionTestUtils;
import java.util.*;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
class JwtServiceTest {
 @Test void issuingFromLoadedAccountAvoidsQueryAndStillRevokesOldSessions(){
  var users=mock(UserAccountRepository.class);
  var user=new UserAccount("jwt@example.invalid","hash");
  UUID id=UUID.randomUUID();
  var service=new JwtService("isolated-test-key-at-least-32-characters!",60);
  ReflectionTestUtils.setField(service,"users",users);
  String token=service.create(id,user.getSessionVersion());
  verifyNoInteractions(users);
  when(users.findById(id)).thenReturn(Optional.of(user));
  assertEquals(id,service.userId(token));
  user.changePassword("new-hash");
  assertThrows(io.jsonwebtoken.JwtException.class,()->service.userId(token));
  assertEquals(id,service.userId(service.create(id,user.getSessionVersion())));
 }
 @Test void anotherSigningKeyCannotAuthenticateToken(){
  var a=new JwtService("first-isolated-test-key-at-least-32-characters!",60);
  var b=new JwtService("second-isolated-test-key-at-least-32-characters!",60);
  assertThrows(io.jsonwebtoken.JwtException.class,()->b.userId(a.create(UUID.randomUUID(),0)));
 }
}
