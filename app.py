
import streamlit as st
import pandas as pd


# ==========================================
# 1. SESSION STATE - მონაცემების შენარჩუნება
# ==========================================

if "students" not in st.session_state:
    st.session_state.students = []


# ==========================================
# 2. SIDEBAR - ნავიგაცია
# ==========================================

st.sidebar.title("🎓 სტუდენტების მართვა")

page = st.sidebar.radio(
    "აირჩიეთ გვერდი:",
    [
        "🏠 მთავარი",
        "➕ სტუდენტის დამატება",
        "📋 სტუდენტების სია",
        "📊 სტატისტიკა"
    ]
)


# ==========================================
# 3. მთავარი გვერდი
# ==========================================

if page == "🏠 მთავარი":

    st.title("🎓 სტუდენტების მართვის სისტემა")

    st.markdown(
        """
        კეთილი იყოს თქვენი მობრძანება სტუდენტების მართვის აპლიკაციაში!

        აქ შეგიძლიათ დაამატოთ სტუდენტები, ნახოთ მათი მონაცემები
        და გაეცნოთ სტატისტიკას.
        """
    )

    students = st.session_state.students

    # სტუდენტების რაოდენობა
    total_students = len(students)

    # საშუალო ქულა
    if total_students > 0:
        average_grade = sum(
            student["grade"] for student in students
        ) / total_students

        # საუკეთესო ქულა
        best_grade = max(
            student["grade"] for student in students
        )
    else:
        average_grade = 0
        best_grade = 0

    # სტატისტიკური მაჩვენებლები
    col1, col2, col3 = st.columns(3)

    col1.metric(
        "სტუდენტების რაოდენობა",
        total_students
    )

    col2.metric(
        "საშუალო ქულა",
        round(average_grade, 2)
    )

    col3.metric(
        "საუკეთესო სტუდენტის ქულა",
        best_grade
    )


# ==========================================
# 4. სტუდენტის დამატება
# ==========================================

elif page == "➕ სტუდენტის დამატება":

    st.title("➕ სტუდენტის დამატება")

    with st.form("student_form"):

        # სახელი და გვარი
        name = st.text_input("სახელი და გვარი")

        # ასაკი
        age = st.number_input(
            "ასაკი",
            min_value=0,
            max_value=120,
            value=18
        )

        # ქალაქი
        city = st.selectbox(
            "ქალაქი",
            [
                "თბილისი",
                "ბათუმი",
                "ქუთაისი",
                "რუსთავი",
                "გორი",
                "სხვა"
            ]
        )

        # პროგრამირების ენა
        language = st.radio(
            "პროგრამირების ენა",
            [
                "Python",
                "Java",
                "JavaScript",
                "C++",
                "C#"
            ]
        )

        # შეფასება
        grade = st.slider(
            "შეფასება (0-100)",
            min_value=0,
            max_value=100,
            value=50
        )

        # დამატებითი კომენტარი
        comment = st.text_area(
            "დამატებითი კომენტარი"
        )

        # დამატების ღილაკი
        submitted = st.form_submit_button(
            "სტუდენტის დამატება"
        )

    # მონაცემების შემოწმება
    if submitted:

        if name.strip() == "":
            st.error("გთხოვთ შეიყვანოთ სახელი და გვარი!")

        elif age < 10 or age > 100:
            st.error("ასაკი უნდა იყოს 10-დან 100-მდე!")

        elif grade < 0 or grade > 100:
            st.error("შეფასება უნდა იყოს 0-დან 100-მდე!")

        else:

            # სტუდენტის მონაცემების Dictionary
            student = {
                "name": name.strip(),
                "age": age,
                "city": city,
                "language": language,
                "grade": grade,
                "comment": comment
            }

            # სტუდენტის დამატება List-ში
            st.session_state.students.append(student)

            st.success(
                f"სტუდენტი {name} წარმატებით დაემატა!"
            )


# ==========================================
# 5. სტუდენტების სია
# ==========================================

elif page == "📋 სტუდენტების სია":

    st.title("📋 სტუდენტების სია")

    students = st.session_state.students

    if len(students) == 0:

        st.info("სტუდენტები ჯერ არ არიან დამატებული.")

    else:

        # მონაცემების DataFrame-ში გადაყვანა
        df = pd.DataFrame(students)

        # ქალაქის მიხედვით ფილტრაცია
        cities = ["ყველა"] + list(df["city"].unique())

        selected_city = st.selectbox(
            "გაფილტრეთ ქალაქის მიხედვით:",
            cities
        )

        if selected_city != "ყველა":
            filtered_df = df[
                df["city"] == selected_city
            ]
        else:
            filtered_df = df

        # სტუდენტების ცხრილი
        st.dataframe(
            filtered_df,
            use_container_width=True
        )

        st.write(
            f"სტუდენტების რაოდენობა: {len(filtered_df)}"
        )

        # დამატებითი ინფორმაციის ჩვენება
        for index, student in enumerate(students):

            with st.expander(
                f"სტუდენტი: {student['name']}"
            ):

                st.write("სახელი და გვარი:", student["name"])
                st.write("ასაკი:", student["age"])
                st.write("ქალაქი:", student["city"])
                st.write(
                    "პროგრამირების ენა:",
                    student["language"]
                )
                st.write("შეფასება:", student["grade"])
                st.write(
                    "დამატებითი კომენტარი:",
                    student["comment"]
                )


# ==========================================
# 6. სტატისტიკა
# ==========================================

elif page == "📊 სტატისტიკა":

    st.title("📊 სტუდენტების სტატისტიკა")

    students = st.session_state.students

    if len(students) == 0:

        st.info(
            "სტატისტიკის სანახავად ჯერ დაამატეთ სტუდენტები."
        )

    else:

        # ყველა სტუდენტის ქულა
        grades = [
            student["grade"] for student in students
        ]

        # საშუალო შეფასება
        average_grade = sum(grades) / len(grades)

        # ყველაზე მაღალი შეფასება
        highest_grade = max(grades)

        # ყველაზე დაბალი შეფასება
        lowest_grade = min(grades)

        # 90 ან მეტი ქულის მქონე სტუდენტები
        excellent_students = sum(
            1 for grade in grades if grade >= 90
        )

        # სტატისტიკური მაჩვენებლები
        st.metric(
            "საშუალო შეფასება",
            round(average_grade, 2)
        )

        col1, col2, col3 = st.columns(3)

        col1.metric(
            "ყველაზე მაღალი ქულა",
            highest_grade
        )

        col2.metric(
            "ყველაზე დაბალი ქულა",
            lowest_grade
        )

        col3.metric(
            "90 ან მეტი ქულის მქონე სტუდენტები",
            excellent_students
        )

        # გრაფიკებისთვის DataFrame
        chart_df = pd.DataFrame({
            "სტუდენტი": [
                student["name"] for student in students
            ],
            "შეფასება": grades
        })

        chart_df = chart_df.set_index("სტუდენტი")

        # ხაზოვანი გრაფიკი
        st.subheader("📈 სტუდენტების შეფასებების გრაფიკი")

        st.line_chart(
            chart_df
        )

        # სვეტოვანი გრაფიკი
        st.subheader("📊 სტუდენტების ქულების ვიზუალიზაცია")

        st.bar_chart(
            chart_df
        )
