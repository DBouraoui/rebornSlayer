require "test_helper"

class PnjsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get pnjs_index_url
    assert_response :success
  end

  test "should get show" do
    get pnjs_show_url
    assert_response :success
  end

  test "should get new" do
    get pnjs_new_url
    assert_response :success
  end

  test "should get create" do
    get pnjs_create_url
    assert_response :success
  end

  test "should get edit" do
    get pnjs_edit_url
    assert_response :success
  end

  test "should get update" do
    get pnjs_update_url
    assert_response :success
  end

  test "should get destroy" do
    get pnjs_destroy_url
    assert_response :success
  end
end
