class ApplicationService
  def self.call(*args, &block)
    new(*args, &block).call
  end
end
# This class is a simple way to organize and run a service object in Ruby.
# Service objects are used to encapsulate business logic that you want to keep
#  separate from other parts of a program, like models or controllers in a
# Rails application.

# Let's break down what this class does:

# class ApplicationService
#   This defines a new class named ApplicationService.

#   def self.call(*args, &block)
#   This is a class method named 'call'. The 'self.' means it's called on the
#   class itself, not on instances.
#   It takes any number of arguments (*args) and an optional block (&block).
#
#     new(*args, &block).call
#     This line creates a new instance of ApplicationService by passing the
#     arguments and block to the 'new' method.
#     Then, it calls the 'call' instance method on that newly created object.
#
#     So, when you use ApplicationService.call(some_args), it actually creates
#     a new ApplicationService object and immediately runs its call method.
#
# This setup is a common pattern for service objects, allowing you to write
#   code like:
#
# ApplicationService.call(params)
# instead of:
# service = ApplicationService.new(params)
# service.call
#
# It's a clean and concise way to use the service without manually creating
# and calling the instance.

# Note: This class doesn't define an instance method named 'call' itself.
# It's intended that subclasses of ApplicationService will define their own
# 'call' method with the actual logic.
# In Ruby, *variable is used to capture or expand an array of arguments.
# When used in a method definition, *variable collects all remaining arguments
# into an array named 'variable'.
# When used in method calls, *variable expands an array into a list of arguments.

# &variable is used to handle blocks.
# In method definitions, &variable captures an explicit block passed to the method
# and converts it into a Proc object named 'variable'.
# In method calls, &variable passes a Proc or block as a block to the method.
# # A block in Ruby is a chunk of code enclosed between do...end or curly braces { }.
# It can be passed to methods to be executed within the method.
# Blocks are a way to group statements and pass them around like objects.
# For example:
#
#   3.times do
#     puts "Hello"
#   end
#
# Here, the block of code inside do...end is executed 3 times.
#
# Blocks can also take parameters and yield values back:
#
#   [1, 2, 3].each do |number|
#     puts number * 2
#   end
#
# Blocks are not objects themselves, but they can be converted into Proc objects using &.
# This allows blocks to be stored in variables, passed as arguments, or called explicitly.
