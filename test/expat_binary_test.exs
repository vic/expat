defmodule Expat.BinaryTest.Patterns do
  use Expat

  defpat weekday(<<weekday::binary-size(2), " : ">>)
  defpat packet(<<len::8, data::binary-size(len), rest::binary>>)
  defpat port(<<port::integer-big-unsigned-size(16)>>) when port > 1023
end

defmodule Expat.BinaryTest do
  use ExUnit.Case
  use Expat

  import __MODULE__.Patterns

  expat def user_port(port()), do: :user
  def user_port(_), do: :system

  expat def prefixed(<<prefix::binary-size(1), weekday(w)>>), do: {prefix, w}

  test "binary size spec can be used in match?" do
    assert Kernel.match?(weekday(), "Mo : ")
    refute Kernel.match?(weekday(), "Mon : ")
  end

  test "binary size spec can be bound" do
    assert weekday(day) = "Tu : "
    assert "Tu" == day
  end

  test "binary size can be a variable from the pattern" do
    assert packet(data: data, rest: rest) = <<3, "abcxyz">>
    assert {"abc", "xyz"} == {data, rest}
  end

  test "binary specs with guards" do
    assert :user == user_port(<<8080::16>>)
    assert :system == user_port(<<22::16>>)
  end

  test "binary specs in expat function heads" do
    assert {"x", "We"} == prefixed("xWe : ")
  end

  test "bang constructor with binary size spec" do
    day = "Fr"
    assert "Fr : " == weekday!(day)
  end
end
