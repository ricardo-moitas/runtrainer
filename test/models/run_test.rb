require "test_helper"

class RunTest < ActiveSupport::TestCase
  test "converts hours, minutes and seconds into seconds" do
    run = Run.new
    run.hours = 1
    run.minutes = 30
    run.seconds = 20
    run.valid?

    assert_equal 5420, run.duration
  end

  test "negative distance is invalid" do
    run = Run.new
    run.distance = -5
    run.date = Date.today

    assert_not run.valid?
    assert_includes run.errors[:distance], "must be greater than 0"
  end

  test "negative hours are invalid" do
    run = Run.new(
      date: Date.today,
      distance: 5,
      hours: -1,
      minutes: 30,
      seconds: 20
    )

    assert_not run.valid?
    assert_includes run.errors[:hours], "must be greater than or equal to 0"
  end

  test "minutes above 59 are invalid" do
    run = Run.new(
      date: Date.today,
      distance: 5,
      hours: 1,
      minutes: 60,
      seconds: 20
    )

    assert_not run.valid?
    assert_includes run.errors[:minutes], "must be less than or equal to 59"
  end

  test "seconds above 59 are invalid" do
    run = Run.new(
      date: Date.today,
      distance: 5,
      hours: 1,
      minutes: 5,
      seconds: 60
    )

    assert_not run.valid?
    assert_includes run.errors[:seconds], "must be less than or equal to 59"
  end

  test "zero duration is invalid" do
    run = Run.new(
      date: Date.today,
      distance: 5,
      hours: 0,
      minutes: 0,
      seconds: 0
    )

    assert_not run.valid?
    assert_not_empty run.errors[:base]
  end

  test "saves a valid run" do
    user = User.create!(
      email: "test@example.com",
      password: "password123"
    )

    run = user.runs.new(
      date: Date.today,
      distance: 5,
      hours: 1,
      minutes: 30,
      seconds: 20
    )

    assert_difference("Run.count", 1) do
      run.save
    end

    saved_run = Run.find(run.id)
    assert_equal 5420, saved_run.duration
  end

  test "does not save a run with invalid distance" do
    user = User.create!(
      email: "test@example.com",
      password: "password123"
    )

    run = user.runs.new(
      date: Date.today,
      distance: -5,
      hours: 1,
      minutes: 30,
      seconds: 20
    )

    assert_no_difference("Run.count") do
      assert_not run.save
    end
  end
end
