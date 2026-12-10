package com.example.indentitypetservice.mapper;

import com.example.indentitypetservice.dto.request.UserCreateRequest;
import com.example.indentitypetservice.dto.request.UserUpdateRequest;
import com.example.indentitypetservice.dto.response.UserResponse;
import com.example.indentitypetservice.model.user_and_pet.User;
import org.springframework.stereotype.Component;

@Component
public class UserMapper {

    public User toEntity(UserCreateRequest request) {
        User entity = new User();
        entity.setEmail(request.getEmail());
        entity.setFullName(request.getFullName());
        entity.setAvatarUrl(request.getAvatarUrl());
        entity.setPhone(request.getPhone());
        return entity;
    }

    public void updateEntity(UserUpdateRequest request, User entity) {
        entity.setFullName(request.getFullName());
        entity.setAvatarUrl(request.getAvatarUrl());
        entity.setPhone(request.getPhone());
    }

    public UserResponse toResponse(User entity) {
        UserResponse response = new UserResponse();
        response.setId(entity.getId());
        response.setEmail(entity.getEmail());
        response.setFullName(entity.getFullName());
        response.setAvatarUrl(entity.getAvatarUrl());
        response.setPhone(entity.getPhone());
        response.setRole(entity.getRole());
        response.setStatus(entity.getStatus());
        response.setCreatedAt(entity.getCreatedAt());
        response.setUpdatedAt(entity.getUpdatedAt());
        return response;
    }
}
