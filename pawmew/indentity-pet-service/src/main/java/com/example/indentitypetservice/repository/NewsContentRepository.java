package com.example.indentitypetservice.repository;

import com.example.indentitypetservice.model.news.NewsContent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface NewsContentRepository extends JpaRepository<NewsContent, UUID> {
}
