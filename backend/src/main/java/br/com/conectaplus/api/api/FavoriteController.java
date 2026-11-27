package br.com.conectaplus.api.api;
import br.com.conectaplus.api.service.FavoriteService;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import java.util.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
@RestController @RequestMapping("/api/favorites")
public class FavoriteController {
 private final FavoriteService service;
 public FavoriteController(FavoriteService s){service=s;}
 @GetMapping public List<ProfileView> list(@AuthenticationPrincipal UUID id){return service.list(id);}
 @PutMapping("/{target}") @ResponseStatus(org.springframework.http.HttpStatus.NO_CONTENT)
 public void add(@AuthenticationPrincipal UUID id,@PathVariable UUID target){service.add(id,target);}
 @DeleteMapping("/{target}") @ResponseStatus(org.springframework.http.HttpStatus.NO_CONTENT)
 public void remove(@AuthenticationPrincipal UUID id,@PathVariable UUID target){service.remove(id,target);}
}
