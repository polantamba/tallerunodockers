package com.polprojects.tallerunodockers.service;

import com.polprojects.tallerunodockers.model.Media;
import com.polprojects.tallerunodockers.repository.MediaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class MediaService {

    @Autowired
    private MediaRepository repository;

    public List<Media> listar() {
        return repository.findAll();
    }

    public Optional<Media> buscarPorId(Long id) {
        return repository.findById(id);
    }

    public Media guardar(Media media) {
        return repository.save(media);
    }

    public Optional<Media> actualizar(Long id, Media datos) {
        return repository.findById(id).map(media -> {
            media.setTitulo(datos.getTitulo());
            media.setTipo(datos.getTipo());
            media.setAnio(datos.getAnio());
            media.setCalificacion(datos.getCalificacion());
            media.setVisto(datos.getVisto());
            return repository.save(media);
        });
    }

    public boolean eliminar(Long id) {
        if (!repository.existsById(id)) {
            return false;
        }
        repository.deleteById(id);
        return true;
    }
}
