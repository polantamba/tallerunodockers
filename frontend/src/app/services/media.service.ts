import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { Media } from '../models/media.model';

@Injectable({ providedIn: 'root' })
export class MediaService {
  private readonly baseUrl = '/api/media';

  constructor(private http: HttpClient) {}

  getAll(): Observable<Media[]> {
    return this.http.get<Media[]>(this.baseUrl);
  }

  create(media: Media): Observable<Media> {
    return this.http.post<Media>(this.baseUrl, media);
  }

  update(id: number, media: Media): Observable<Media> {
    return this.http.put<Media>(`${this.baseUrl}/${id}`, media);
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
