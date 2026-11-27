package br.com.conectaplus.api.service;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.domain.Favorite;
import br.com.conectaplus.api.repository.*;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
@Service
public class FavoriteService {
 private final FavoriteRepository favorites;
 private final UserAccountRepository users;
 private final UserBlockRepository blocks;
 private final UserSettingsRepository settings;
 public FavoriteService(FavoriteRepository f,UserAccountRepository u,UserBlockRepository b,UserSettingsRepository s){favorites=f;users=u;blocks=b;settings=s;}
 private boolean visible(UUID owner,UUID target){return !blocks.existsByBlockerIdAndBlockedId(owner,target)
  && !blocks.existsByBlockerIdAndBlockedId(target,owner)
  && settings.findByUserId(target).map(s->s.isShowInExplore()).orElse(true);}
 @Transactional(readOnly=true)
 public List<ProfileView> list(UUID owner){return favorites.findByOwnerId(owner).stream()
  .map(Favorite::getTarget).filter(u->visible(owner,u.getId())).map(ApiMapper::profile).toList();}
 @Transactional
 public void add(UUID owner,UUID target){
  if(owner.equals(target))throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"Escolha outro perfil.");
  var account=users.lockById(owner).orElseThrow(()->new ResponseStatusException(HttpStatus.UNAUTHORIZED));
  var other=users.findById(target).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND));
  if(!visible(owner,target))throw new ResponseStatusException(HttpStatus.NOT_FOUND,"Perfil indisponível.");
  if(!favorites.existsByOwnerIdAndTargetId(owner,target))favorites.save(new Favorite(account,other));
 }
 @Transactional
 public void remove(UUID owner,UUID target){favorites.deleteByOwnerIdAndTargetId(owner,target);}
}
