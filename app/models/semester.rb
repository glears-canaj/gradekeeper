class Semester
  include Comparable

  TERMS = %w[Winter Spring Summer Fall].freeze
  PATTERN = /\A(Winter|Spring|Summer|Fall)\s*(\d{4})\z/i

  attr_reader :term, :year

  def self.parse(value)
    return value if value.is_a?(self)
    return nil if value.nil?

    match = PATTERN.match(value.to_s.strip)
    return nil unless match

    new(match[1].capitalize, match[2].to_i)
  end

  def self.valid?(value)
    !parse(value).nil?
  end

  def self.normalize(value)
    parse(value)&.code
  end

  def self.current(date = Date.current)
    term = case date.month
    when 1..3 then "Winter"
    when 4..6 then "Spring"
    when 7..8 then "Summer"
    else "Fall"
    end
    new(term, date.year)
  end

  def self.recent_codes(codes, limit: 5, up_to: current)
    codes.filter_map { |c| parse(c) }
      .uniq
      .select { |s| s <= up_to }
      .sort
      .reverse
      .first(limit)
      .map(&:code)
  end

  def initialize(term, year)
    normalized_term = term.to_s.capitalize
    raise ArgumentError, "Invalid term: #{term}" unless TERMS.include?(normalized_term)
    raise ArgumentError, "Invalid year: #{year}" unless year.is_a?(Integer) && year.between?(1900, 2100)

    @term = normalized_term
    @year = year
  end

  def code
    "#{term}#{year}"
  end

  def display
    "#{term} #{year}"
  end

  def to_s
    code
  end

  def <=>(other)
    other = self.class.parse(other) unless other.is_a?(self.class)
    return nil unless other

    [ year, TERMS.index(term) ] <=> [ other.year, TERMS.index(other.term) ]
  end

  def eql?(other)
    other.is_a?(self.class) && year == other.year && term == other.term
  end

  def hash
    [ year, term ].hash
  end
end
