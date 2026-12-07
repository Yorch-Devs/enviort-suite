module UsersQueries
  class LoadNonSystemUsers
    def self.call(...)
      new.call(...)
    end

    def call
      users
    end

    private

    def users
      @users ||= User
                 .where
                 .not(role: :system)
                 .order(:name)
    end
  end
end
