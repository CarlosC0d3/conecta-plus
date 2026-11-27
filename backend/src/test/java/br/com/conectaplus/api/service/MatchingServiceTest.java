package br.com.conectaplus.api.service;
import br.com.conectaplus.api.domain.*;
import br.com.conectaplus.api.repository.*;
import java.time.LocalDate;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.web.server.ResponseStatusException;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class MatchingServiceTest {
 UserAccountRepository users=mock(UserAccountRepository.class);
 ConnectionRequestRepository connections=mock(ConnectionRequestRepository.class);
 UserBlockRepository blocks=mock(UserBlockRepository.class);
 UserSettingsRepository settings=mock(UserSettingsRepository.class);
 MatchingProvider provider=mock(MatchingProvider.class);
 MatchingService service=new MatchingService(users,connections,blocks,settings,provider,true);
 UserAccount user(){var u=new UserAccount("test@example.invalid","hash");ReflectionTestUtils.setField(u,"id",UUID.randomUUID());u.attachProfile(new Profile("Teste",LocalDate.of(1960,1,1),"Aracaju","SE"));return u;}
 @Test void nonexistentUserAndEmptyCandidates(){
  assertEquals(404,assertThrows(ResponseStatusException.class,()->service.suggestions(UUID.randomUUID())).getStatusCode().value());
  var u=user();when(users.findById(u.getId())).thenReturn(Optional.of(u));when(users.findAll(any(org.springframework.data.domain.Pageable.class))).thenReturn(new org.springframework.data.domain.PageImpl<>(List.of(u)));
  assertTrue(service.suggestions(u.getId()).isEmpty());verifyNoInteractions(provider);
 }
 @Test void onlyKnownCandidatesSortedByRealScore(){
  var u=user();var b=user();var c=user();when(users.findById(u.getId())).thenReturn(Optional.of(u));when(users.findAll(any(org.springframework.data.domain.Pageable.class))).thenReturn(new org.springframework.data.domain.PageImpl<>(List.of(u,b,c)));
  when(provider.rank(eq(u.getProfile()),anyList())).thenReturn(List.of(new MatchingProvider.Rating(b.getId(),.1,"A","v1","synthetic"),new MatchingProvider.Rating(c.getId(),.9,"B","v1","synthetic"),new MatchingProvider.Rating(UUID.randomUUID(),1,"Invalid","v1","synthetic")));
  var result=service.suggestions(u.getId());assertEquals(List.of(c.getId(),b.getId()),result.stream().map(r->r.userId()).toList());
 }
 @Test void optOutDoesNotCallModel(){
  var u=user();when(users.findById(u.getId())).thenReturn(Optional.of(u));
  var pref=mock(UserSettings.class);when(settings.findByUserId(u.getId())).thenReturn(Optional.of(pref));
  when(pref.isReceiveAiRecommendations()).thenReturn(false);assertTrue(service.suggestions(u.getId()).isEmpty());verifyNoInteractions(provider);
 }
 @Test void ranksCandidatesBeyondTheFirstDatabasePage() {
  var u=user();var last=user();when(users.findById(u.getId())).thenReturn(Optional.of(u));
  var p0=org.springframework.data.domain.PageRequest.of(0,30,org.springframework.data.domain.Sort.by("id"));
  var p1=org.springframework.data.domain.PageRequest.of(1,30,org.springframework.data.domain.Sort.by("id"));
  // Thirty distinct accounts in the first page; the best match is on the next page.
  var initial=new java.util.ArrayList<UserAccount>();for(int i=0;i<30;i++)initial.add(user());
  when(users.findAll(p0)).thenReturn(new org.springframework.data.domain.PageImpl<>(initial,p0,31));
  when(users.findAll(p1)).thenReturn(new org.springframework.data.domain.PageImpl<>(List.of(last),p1,31));
  when(provider.rank(eq(u.getProfile()),anyList())).thenAnswer(invocation -> {
   List<Profile> candidates=invocation.getArgument(1);
   return candidates.stream().map(p->new MatchingProvider.Rating(p.getUser().getId(),p==last.getProfile()?.99:.1,"Teste","v1","synthetic")).toList();
  });
  var result=service.suggestions(u.getId());assertEquals(last.getId(),result.get(0).userId());assertEquals(15,result.size());
  verify(provider,times(2)).rank(eq(u.getProfile()),anyList());
 }
}
