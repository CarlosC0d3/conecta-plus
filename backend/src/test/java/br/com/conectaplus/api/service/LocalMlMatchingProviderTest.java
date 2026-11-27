package br.com.conectaplus.api.service;
import br.com.conectaplus.api.domain.*;
import java.time.LocalDate;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import org.springframework.web.server.ResponseStatusException;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.*;
import static org.springframework.test.web.client.response.MockRestResponseCreators.*;
import org.springframework.http.MediaType;

class LocalMlMatchingProviderTest {
 static final String URL="http://127.0.0.1:18090/rank";
 static final String TOKEN="isolated-test-token-at-least-32-characters";
 Profile profile(){
  var user=new UserAccount("private@example.invalid","hash");
  ReflectionTestUtils.setField(user,"id",UUID.randomUUID());
  var p=new Profile("Private Name",LocalDate.of(1960,1,1),"Aracaju","SE");user.attachProfile(p);return p;
 }
 String row(String id,String score){return "{\"matches\":[{\"candidateId\":\""+id+"\",\"score\":"+score+",\"explanation\":\"Interesse informado\",\"modelVersion\":\"synthetic-v1\",\"trainingDataOrigin\":\"synthetic\",\"validatedOnRealUsers\":false}]}";}
 @Test void mapsOpaqueCandidatesAndMinimizesData(){
  var b=RestClient.builder();var server=MockRestServiceServer.bindTo(b).build();
  // Bind mock after production constructor sets its bounded request factory.
  var provider=new LocalMlMatchingProvider(b,URL,TOKEN,true);
  server=MockRestServiceServer.bindTo(b).build();ReflectionTestUtils.setField(provider,"client",b.build());
  var a=profile();var c=profile();
  server.expect(requestTo(URL)).andExpect(header("X-ML-Token",TOKEN))
   .andExpect(content().string(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("private@example"))))
   .andExpect(content().string(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString(a.getUser().getId().toString()))))
   .andRespond(withSuccess(row("c0","0.7"),MediaType.APPLICATION_JSON));
  var result=provider.rank(a,List.of(c));assertEquals(c.getUser().getId(),result.get(0).userId());assertEquals(.7,result.get(0).score());server.verify();
 }
 @Test void invalidCandidateAndScoreAndRemoteHostRejected(){
  assertThrows(IllegalArgumentException.class,()->new LocalMlMatchingProvider(RestClient.builder(),"https://example.com/rank",TOKEN,true));
  for(String body:List.of(row("c99","0.2"),row("c0","1.2"),"{}")){
   var b=RestClient.builder();var provider=new LocalMlMatchingProvider(b,URL,TOKEN,true);
   var server=MockRestServiceServer.bindTo(b).build();ReflectionTestUtils.setField(provider,"client",b.build());
   server.expect(requestTo(URL)).andRespond(withSuccess(body,MediaType.APPLICATION_JSON));
   assertThrows(ResponseStatusException.class,()->provider.rank(profile(),List.of(profile())));server.verify();
  }
 }
 @Test void unavailableDoesNotFallback(){
  var p=new LocalMlMatchingProvider(RestClient.builder(),URL,"",false);
  assertTrue(p.rank(profile(),List.of()).isEmpty());
  assertEquals(503,assertThrows(ResponseStatusException.class,()->p.rank(profile(),List.of(profile()))).getStatusCode().value());
 }
 @Test void disabledSyntheticAndServiceFailureReturn503(){
  for(boolean synthetic:List.of(false,true)){
   var b=RestClient.builder();var provider=new LocalMlMatchingProvider(b,URL,TOKEN,synthetic);
   var server=MockRestServiceServer.bindTo(b).build();ReflectionTestUtils.setField(provider,"client",b.build());
   if(synthetic)server.expect(requestTo(URL)).andRespond(withServerError());
   else server.expect(requestTo(URL)).andRespond(withSuccess(row("c0","0.6"),MediaType.APPLICATION_JSON));
   assertEquals(503,assertThrows(ResponseStatusException.class,()->provider.rank(profile(),List.of(profile()))).getStatusCode().value());server.verify();
  }
 }
}
