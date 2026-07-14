package com.polprojects.tallerunodockers.controller;

import com.polprojects.tallerunodockers.model.Media;
import com.polprojects.tallerunodockers.repository.MediaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/media")
public class MediaController {

    @Autowired
    private MediaRepository mediaRepository;

    @GetMapping
    public List<Media> getAllMedia() {
        return mediaRepository.findAll();
    }

    @PostMapping
    public Media createMedia(@RequestBody Media media) {
        return mediaRepository.save(media);
    }
}