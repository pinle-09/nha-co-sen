package com.example.indentitypetservice.mapper;

import com.example.indentitypetservice.dto.request.AnimalCategoryCreateRequest;
import com.example.indentitypetservice.dto.request.AnimalCategoryUpdateRequest;
import com.example.indentitypetservice.dto.response.AnimalCategoryResponse;
import com.example.indentitypetservice.model.user_and_pet.AnimalCategory;
import org.springframework.stereotype.Component;

@Component
public class AnimalCategoryMapper {

    public AnimalCategory toEntity(AnimalCategoryCreateRequest request) {
        AnimalCategory entity = new AnimalCategory();
        entity.setName(request.getName());
        entity.setSlug(request.getSlug());
        entity.setIconUrl(request.getIconUrl());
        entity.setDescription(request.getDescription());
        entity.setDisplayOrder(request.getDisplayOrder());
        entity.setIsActive(request.getIsActive());
        return entity;
    }

    public void updateEntity(AnimalCategoryUpdateRequest request, AnimalCategory entity) {
        entity.setName(request.getName());
        entity.setSlug(request.getSlug());
        entity.setIconUrl(request.getIconUrl());
        entity.setDescription(request.getDescription());
        entity.setDisplayOrder(request.getDisplayOrder());
        entity.setIsActive(request.getIsActive());
    }

    public AnimalCategoryResponse toResponse(AnimalCategory entity) {
        AnimalCategoryResponse response = new AnimalCategoryResponse();
        response.setId(entity.getId());
        response.setName(entity.getName());
        response.setSlug(entity.getSlug());
        response.setIconUrl(entity.getIconUrl());
        response.setDescription(entity.getDescription());
        response.setDisplayOrder(entity.getDisplayOrder());
        response.setIsActive(entity.getIsActive());
        return response;
    }
}
