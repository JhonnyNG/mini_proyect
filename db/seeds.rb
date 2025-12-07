# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Creando usuarios de prueba..."

# Crear usuario admin
admin = User.find_or_create_by!(
  email: 'admin@blog.com'
) do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = :admin
end

# Crear usuario moderador
moderator = User.find_or_create_by!(
  email: 'moderator@blog.com'
) do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = :moderator
end

puts "✅ Usuarios creados:"
puts "   Admin: #{admin.email} (password123)"
puts "   Moderador: #{moderator.email} (password123)"

