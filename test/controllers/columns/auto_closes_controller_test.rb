require "test_helper"

class Columns::AutoClosesControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in_as :kevin
    @column = columns(:writebook_in_progress)
  end

  test "disabling auto close" do
    assert_not @column.auto_close_disabled?

    post column_auto_close_path(@column), as: :turbo_stream
    assert_response :success

    assert @column.reload.auto_close_disabled?
  end

  test "enabling auto close" do
    @column.update!(auto_close_disabled: true)

    delete column_auto_close_path(@column), as: :turbo_stream
    assert_response :success

    assert_not @column.reload.auto_close_disabled?
  end

  test "toggling auto close replaces the column" do
    post column_auto_close_path(@column), as: :turbo_stream

    assert_turbo_stream action: :replace, target: dom_id(@column)
  end

  test "enabling auto close resets last_active_at for all cards in column" do
    @column.update!(auto_close_disabled: true)
    card = cards(:logo)
    card.update!(column: @column, last_active_at: 1.year.ago)

    freeze_time do
      delete column_auto_close_path(@column), as: :turbo_stream

      assert_equal Time.current, card.reload.last_active_at
    end
  end

  test "users can only toggle auto close in boards they have access to" do
    post column_auto_close_path(@column), as: :turbo_stream
    assert_response :success

    boards(:writebook).update! all_access: false
    boards(:writebook).accesses.revoke_from users(:kevin)

    post column_auto_close_path(@column), as: :turbo_stream
    assert_response :not_found
  end
end