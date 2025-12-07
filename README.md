# Blog App

Sistema de blog simple con Rails 8, PostgreSQL, Devise y CanCanCan.

## Usuarios por defecto

```
Admin:      admin@blog.com        (password123)
Moderador:  moderator@blog.com    (password123)
```

## Inicio rápido

```bash
# 1. Instalar dependencias
bundle install

# 2. Crear base de datos (si es primera vez)
bundle exec rails db:create
bundle exec rails db:migrate
bundle exec rails db:seed

# 3. Iniciar servidor
bundle exec rails server
```

Acceder a: `http://localhost:3000`

## Estructura

- `app/models/` - Modelos (User, Article, Ability)
- `app/controllers/` - Controladores (Articles, Dashboard)
- `app/views/` - Vistas (Formularios y layouts)
- `config/` - Configuración de la aplicación
- `db/` - Base de datos y migraciones

## Tecnologías

- Ruby on Rails 8.1.1
- PostgreSQL 18.0
- Devise (Autenticación)
- CanCanCan (Autorización)

bundle exec rails db:migrate

# Cargar datos de prueba
bundle exec rails db:seed
```

### 5. Iniciar el Servidor

```bash
bundle exec rails server
```

El servidor estará disponible en: **http://localhost:3000**

## 👤 Usuarios de Prueba

Después de ejecutar `db:seed`, puedes iniciar sesión con:

| Email | Contraseña | Rol |
|-------|-----------|-----|
| admin@blog.com | password123 | Admin (acceso total) |
| moderator@blog.com | password123 | Moderador (crear/editar/eliminar) |
| user@blog.com | password123 | Usuario (crear/editar su contenido) |

## 🏗️ Estructura del Proyecto

```
blog_app/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb       # Manejo de errores y abilities
│   │   ├── articles_controller.rb          # CRUD de artículos
│   │   └── dashboard_controller.rb         # Dashboard para usuarios
│   ├── models/
│   │   ├── user.rb                         # Modelo User con Devise y roles
│   │   ├── article.rb                      # Modelo Article
│   │   └── ability.rb                      # Permisos con CanCanCan
│   └── views/
│       ├── layouts/application.html.erb    # Layout principal
│       ├── articles/
│       │   ├── index.html.erb              # Lista de artículos
│       │   ├── show.html.erb               # Ver artículo
│       │   ├── new.html.erb                # Crear artículo
│       │   ├── edit.html.erb               # Editar artículo
│       │   └── _form.html.erb              # Formulario compartido
│       └── dashboard/
│           └── index.html.erb              # Dashboard
├── config/
│   ├── routes.rb                           # Rutas de la aplicación
│   ├── database.yml                        # Configuración de PostgreSQL
│   └── environments/development.rb         # Configuración de desarrollo
├── db/
│   ├── migrate/                            # Migraciones
│   └── seeds.rb                            # Datos de prueba
└── SETUP_POSTGRESQL.md                     # Guía de configuración PostgreSQL
```

## 🔐 Sistema de Roles y Permisos

### Roles Disponibles

| Rol | Leer Artículos | Crear Artículos | Editar Artículos | Eliminar Artículos | Dashboard |
|-----|----------------|-----------------|------------------|-------------------|-----------|
| Usuario | ✅ | ✅ Solo propios | ✅ Solo propios | ✅ Solo propios | ✅ Propio |
| Moderador | ✅ | ✅ Todos | ✅ Todos | ✅ Todos | ✅ Completo |
| Admin | ✅ | ✅ Todos | ✅ Todos | ✅ Todos | ✅ Completo |

### Implementación con CanCanCan

Los permisos se definen en `app/models/ability.rb`:

```ruby
class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    can :read, Article
    
    return unless user.persisted?

    if user.admin?
      can :manage, :all
    elsif user.moderator?
      can :create, Article
      can :update, Article
      can :destroy, Article, user_id: user.id
    elsif user.user?
      can :create, Article
      can :update, Article, user_id: user.id
      can :destroy, Article, user_id: user.id
    end
  end
end
```

## 📚 Endpoints y Rutas

```
GET    /                              # Home (lista de artículos)
GET    /articles                      # Lista de artículos
GET    /articles/new                  # Formulario para crear artículo
POST   /articles                      # Crear artículo
GET    /articles/:id                  # Ver artículo
GET    /articles/:id/edit             # Formulario para editar
PATCH  /articles/:id                  # Actualizar artículo
DELETE /articles/:id                  # Eliminar artículo

GET    /users/sign_up                 # Registro
GET    /users/sign_in                 # Inicio de sesión
DELETE /users/sign_out                # Cerrar sesión

GET    /dashboard                     # Dashboard
```

## 🛠️ Gemas Principales

- **devise**: Autenticación y gestión de usuarios
- **cancancan**: Autorización basada en roles
- **pg**: Adaptador PostgreSQL
- **rails**: Framework web

## 📝 Comandos Útiles

```bash
# Consola interactiva de Rails
bundle exec rails console

# Ver todas las rutas
bundle exec rails routes

# Ver migraciones pendientes
bundle exec rails db:migrate:status

# Reiniciar la base de datos (⚠️ borra todos los datos)
bundle exec rails db:drop db:create db:migrate db:seed

# Ver logs en tiempo real
tail -f log/development.log
```

## 🔧 Solución de Problemas

### No puedo conectarme a PostgreSQL

1. Verifica que PostgreSQL está ejecutándose en Windows
2. Comprueba que el puerto 5432 está disponible
3. Revisa las credenciales en `config/database.yml`
4. Lee `SETUP_POSTGRESQL.md` para más detalles

### Error: "Unknown authentication method"

Actualiza `config/database.yml` con las credenciales correctas de PostgreSQL.

### La aplicación no se inicia

Asegúrate de:
- Tener Ruby 3.2.0 o superior
- Haber ejecutado `bundle install`
- Haber ejecutado las migraciones: `rails db:migrate`

## 📖 Próximos Pasos (Tareas Opcionales)

### Nivel Intermedio
- [ ] Agregar campo `published:boolean` a artículos
- [ ] Implementar sistema de comentarios
- [ ] Agregar paginación con `kaminari`
- [ ] Implementar búsqueda de artículos

### Nivel Avanzado
- [ ] Crear panel de administración más completo
- [ ] Subida de imágenes con Active Storage
- [ ] Sistema de etiquetas (tags)
- [ ] API REST con autenticación JWT

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 👨‍💻 Autor

Sistema de Blog desarrollado con fines educativos.

---

**¿Necesitas ayuda?** Revisa `SETUP_POSTGRESQL.md` para instrucciones detalladas de configuración.

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...
