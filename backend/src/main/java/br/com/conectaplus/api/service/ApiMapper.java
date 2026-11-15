package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;

public final class ApiMapper {
    private ApiMapper() {
    }

    public static ProfileView profile(UserAccount user) {
        Profile profile = user.getProfile();
        if (profile == null) return null;
        return profile(user, 5.0, 0);
    }

    public static ProfileView profile(UserAccount user, Double avgRating, Integer reviewCount) {
        Profile profile = user.getProfile();
        if (profile == null) return null;
        return ProfileView.of(
                user.getId(),
                user.getEmail(),
                profile.getFullName(),
                profile.getBirthDate(),
                profile.getCity(),
                profile.getState(),
                profile.getBio(),
                profile.getAvatarUrl(),
                profile.getConnectionGoal(),
                profile.getSkillsOffered(),
                profile.getNeeds(),
                profile.getInterests(),
                avgRating,
                reviewCount);
    }

    public static ProfileView profile(Profile profile) {
        if (profile == null) return null;
        return profile(profile.getUser(), 5.0, 0);
    }
}
