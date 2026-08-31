import { Component, OnInit, computed, signal } from '@angular/core';
import { DecimalPipe } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Media } from './models/media.model';
import { MediaService } from './services/media.service';

type SortField = 'anio' | 'calificacion';
type SortDir = 'asc' | 'desc';

const EMPTY_FORM: Media = {
  titulo: '',
  tipo: '',
  anio: null,
  calificacion: null,
  visto: false,
};

@Component({
  selector: 'app-root',
  imports: [FormsModule, DecimalPipe],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App implements OnInit {
  protected readonly title = signal('Media Manager');

  mediaList = signal<Media[]>([]);
  loading = signal(false);
  loadError = signal<string | null>(null);
  actionError = signal<string | null>(null);

  formOpen = signal(false);
  formSubmitted = signal(false);
  editingId = signal<number | null>(null);
  saving = signal(false);
  formModel: Media = { ...EMPTY_FORM };

  deleteTarget = signal<Media | null>(null);
  deleting = signal(false);

  searchTerm = signal('');
  typeFilter = signal('');
  sortField = signal<SortField | null>(null);
  sortDir = signal<SortDir>('asc');

  totalCount = computed(() => this.mediaList().length);

  avgRating = computed(() => {
    const list = this.mediaList().filter((m) => m.calificacion !== null && m.calificacion !== undefined);
    if (!list.length) return 0;
    const sum = list.reduce((acc, m) => acc + (m.calificacion ?? 0), 0);
    return sum / list.length;
  });

  vistosCount = computed(() => this.mediaList().filter((m) => m.visto).length);

  filteredList = computed(() => {
    let list = this.mediaList();

    const term = this.searchTerm().trim().toLowerCase();
    if (term) {
      list = list.filter((m) => m.titulo.toLowerCase().includes(term));
    }

    const type = this.typeFilter();
    if (type) {
      list = list.filter((m) => m.tipo === type);
    }

    const field = this.sortField();
    if (field) {
      const dir = this.sortDir() === 'asc' ? 1 : -1;
      list = [...list].sort((a, b) => {
        const av = a[field] ?? -Infinity;
        const bv = b[field] ?? -Infinity;
        return av < bv ? -1 * dir : av > bv ? 1 * dir : 0;
      });
    }

    return list;
  });

  constructor(private mediaService: MediaService) {}

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.loadError.set(null);
    this.mediaService.getAll().subscribe({
      next: (data) => {
        this.mediaList.set(data);
        this.loading.set(false);
      },
      error: () => {
        this.loadError.set('No se pudo conectar con la API. Verifica que el backend esté disponible.');
        this.loading.set(false);
      },
    });
  }

  sortBy(field: SortField): void {
    if (this.sortField() === field) {
      this.sortDir.set(this.sortDir() === 'asc' ? 'desc' : 'asc');
    } else {
      this.sortField.set(field);
      this.sortDir.set('asc');
    }
  }

  get isFormValid(): boolean {
    const m = this.formModel;
    if (!m.titulo || !m.titulo.trim()) return false;
    if (m.tipo !== 'pelicula' && m.tipo !== 'serie') return false;
    if (m.anio !== null && m.anio !== undefined && m.anio < 1900) return false;
    if (m.calificacion !== null && m.calificacion !== undefined && (m.calificacion < 0 || m.calificacion > 10)) return false;
    return true;
  }

  openCreateForm(): void {
    this.editingId.set(null);
    this.formModel = { ...EMPTY_FORM };
    this.formSubmitted.set(false);
    this.actionError.set(null);
    this.formOpen.set(true);
  }

  startEdit(item: Media): void {
    this.editingId.set(item.id ?? null);
    this.formModel = { ...item };
    this.formSubmitted.set(false);
    this.actionError.set(null);
    this.formOpen.set(true);
  }

  closeForm(): void {
    this.formOpen.set(false);
    this.editingId.set(null);
    this.formModel = { ...EMPTY_FORM };
    this.formSubmitted.set(false);
  }

  submit(): void {
    this.formSubmitted.set(true);
    if (!this.isFormValid) return;

    this.saving.set(true);
    this.actionError.set(null);
    const id = this.editingId();

    const request$ = id ? this.mediaService.update(id, this.formModel) : this.mediaService.create(this.formModel);

    request$.subscribe({
      next: () => {
        this.saving.set(false);
        this.closeForm();
        this.load();
      },
      error: () => {
        this.saving.set(false);
        this.actionError.set('No se pudo guardar el registro. Intenta nuevamente.');
      },
    });
  }

  askDelete(item: Media): void {
    this.actionError.set(null);
    this.deleteTarget.set(item);
  }

  cancelDelete(): void {
    this.deleteTarget.set(null);
  }

  confirmDelete(): void {
    const item = this.deleteTarget();
    if (!item || item.id === undefined) return;

    this.deleting.set(true);
    this.mediaService.delete(item.id).subscribe({
      next: () => {
        this.deleting.set(false);
        this.deleteTarget.set(null);
        this.load();
      },
      error: () => {
        this.deleting.set(false);
        this.deleteTarget.set(null);
        this.actionError.set('No se pudo eliminar el registro.');
      },
    });
  }

  ratingClass(cal: number | null | undefined): string {
    if (cal === null || cal === undefined) return 'badge-neutral';
    if (cal >= 9) return 'badge-rating-high';
    if (cal >= 7) return 'badge-rating-mid';
    return 'badge-rating-low';
  }

  typeClass(tipo: string): string {
    return tipo === 'pelicula' ? 'tag-pelicula' : tipo === 'serie' ? 'tag-serie' : 'tag-neutral';
  }
}
