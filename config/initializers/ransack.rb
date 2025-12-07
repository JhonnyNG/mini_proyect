Ransack.configure do |config|
  config.add_predicate 'date_between',
    arel_predicate: 'between',
    formatter: proc { |v| v.split(',') },
    validator: proc { |v| v.present? }
end
