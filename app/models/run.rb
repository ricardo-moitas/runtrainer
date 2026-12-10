class Run < ApplicationRecord
  attr_accessor :hours, :minutes, :seconds
  belongs_to :user
  has_many :messages, dependent: :destroy

  before_validation :convert_to_seconds
  validate :duration_must_be_greater_than_zero
  validates :date, presence: true
  validates :distance, presence: true
  validates :distance, numericality: { greater_than: 0 }, allow_blank: true
  validates :hours, presence: true, numericality: { greater_than_or_equal_to: 0, only_integer: true }
  validates :minutes, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 59, only_integer: true }
  validates :seconds, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 59, only_integer: true }

  def hours
    @hours.presence || (duration / 3600 if duration.present?)
  end

  def minutes
    @minutes.presence || ((duration % 3600) / 60 if duration.present?)
  end

  def seconds
    @seconds.presence || (duration % 60 if duration.present?)
  end

  private

  def convert_to_seconds
    self.duration = ((hours || 0).to_i * 3600) +
                    ((minutes || 0).to_i * 60) +
                    (seconds || 0).to_i
  end

  def duration_must_be_greater_than_zero
    errors.add(:base, "must be greater than zero") if self.duration <= 0
  end
end
