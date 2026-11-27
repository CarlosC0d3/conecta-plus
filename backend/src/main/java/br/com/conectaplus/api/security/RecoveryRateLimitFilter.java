package br.com.conectaplus.api.security;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
@Component
public class RecoveryRateLimitFilter extends OncePerRequestFilter {
 private final Map<String,Integer> counts=new HashMap<>();
 private long window=System.currentTimeMillis();
 private int total;
 private synchronized boolean allow(String ip){
  long now=System.currentTimeMillis();
  if(now-window>=60000){counts.clear();total=0;window=now;}
  if(total>=100 || counts.getOrDefault(ip,0)>=5)return false;
  total++;counts.merge(ip,1,Integer::sum);return true;
 }
 @Override protected void doFilterInternal(HttpServletRequest request,HttpServletResponse response,FilterChain chain)throws ServletException,IOException{
  String path=request.getRequestURI();
  if("POST".equals(request.getMethod()) && (path.equals("/api/auth/forgot-password") || path.equals("/api/auth/reset-password")) && !allow(request.getRemoteAddr())){
   response.setStatus(429);response.setHeader("Retry-After","60");response.setContentType("application/json;charset=UTF-8");
   response.getWriter().write("{\"message\":\"Muitas tentativas. Aguarde um minuto.\"}");return;
  }
  chain.doFilter(request,response);
 }
}
